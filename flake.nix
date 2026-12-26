{
  description = "Dracon Utilities — CLI binaries for dracon system services";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";

    # RESTORED 2026-09-27 (audit decision D1): the utilities are nested
    # standalone repositories, NOT tracked by this parent (they are listed
    # in .gitignore and carry their own .git). The 2026-08-22 monorepo
    # conversion deleted these inputs, and `mergedSrc` below then built
    # from `${self}` — which, on a fresh clone, contains no utility source
    # at all, so every `nix build` failed. The invisible half of that
    # regression was that CI only ever ran `nix flake check --no-build`,
    # which never realises a derivation.
    #
    # Each input names a BRANCH (`/main`); flake.lock is the actual pin.
    # scripts/check-nested-pins.py asserts that the flake.lock rev, the
    # ci.yml `ref:`, and the local nested HEAD all agree, so moving a
    # utility is an explicit, reviewable lockfile change.
    dracon-sync-src = {
      url = "github:DraconDev/dracon-sync/main";
      # The utilities ship no flake.nix of their own; they are plain
      # source trees, not flakes.
      flake = false;
    };
    dracon-system-src = {
      url = "github:DraconDev/dracon-system/main";
      flake = false;
    };
    dracon-warden-src = {
      url = "github:DraconDev/dracon-warden/main";
      flake = false;
    };
  };

  # The `*-src` inputs have hyphens in their names, which cannot be bound
  # as positional function arguments in Nix, so they are taken from the
  # attribute set instead. The `...` is REQUIRED: without it Nix rejects
  # the three extra inputs as unexpected arguments and evaluation fails
  # (this only shows up on a clean evaluation, e.g. a fresh clone or
  # `nix flake check`).
  outputs = inputs@{
    self,
    nixpkgs,
    flake-utils,
    ...
  }:
  let
    draconSyncSrc = inputs."dracon-sync-src";
    draconSystemSrc = inputs."dracon-system-src";
    draconWardenSrc = inputs."dracon-warden-src";
  in
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };

        # CHANGED 2026-08-22 (monorepo conversion): the utilities live in
        # this repo under dracon-{sync,system,warden}/, so the merged tree
        # is just the repo itself — no external -src inputs to splice.
        # Layout inside mergedSrc:
        #   dracon-utilities/   <- workspace root (Cargo.toml, Cargo.lock, crates)
        #   dracon-utilities/dracon-sync/   <- workspace member
        #   dracon-utilities/dracon-system/ <- workspace member
        #   dracon-utilities/dracon-warden/ <- workspace member
        # REVERTED 2026-09-27 (audit decision D1): that comment described
        # a layout this repo no longer has. The three utility directories
        # are gitignored nested clones, so `${self}` contributes no utility
        # source and `buildRustPackage` had no Cargo.toml to find. Each
        # `*-src` input is spliced in at its workspace-member path. The
        # `rm -rf` first makes the result deterministic when a developer
        # runs the flake from a worktree that happens to hold live
        # checkouts, instead of silently splicing a mix of the pinned
        # revision and whatever is on disk.
        mergedSrc = pkgs.runCommand "dracon-merged-src" {} ''
          mkdir -p $out/dracon-utilities
          # CHANGED 2026-10-09 (audit decision D7): the parent deliberately
          # tracks ~26 MB of `pi-session-*.html` / `codex-session-*.md`
          # agent-session transcripts (commit-all policy: deliberates are
          # content, history, not scratch), but no build input needs them,
          # and `cp -r ${self}/.` copied every one of them into the merged
          # tree and thus into every `nix build .#default` store path. The
          # tar copy below excludes those two basename globs so the
          # transcripts never enter the build sandbox or the output.
          # `${self}` contributes only meta files, so the excluded set is
          # exactly these root-level transcripts; the three utility trees
          # are spliced from their pinned inputs after this and any
          # `dracon-system/pi-session-*.html` in that repo remains that
          # repo's content. pipefail is set explicitly so a failing source
          # tar cannot be masked by a succeeding extraction.
          set -euo pipefail
          tar -C ${self} -cf - \
            --exclude='pi-session-*.html' \
            --exclude='codex-session-*.md' \
            . \
            | tar -C $out/dracon-utilities -xf -
          # `tar` archives the top-level `.` entry itself, so the
          # extraction above resets `dracon-utilities` to the source
          # store path's mode (r-xr-xr-x) and the utility splices below
          # then fail with "cannot create directory ... Permission
          # denied" (caught by building the derivation alone, not in CI:
          # ci.yml runs `nix flake check --no-build`). `cp -r` never had
          # this behavior because it leaves the mkdir'd destination's own
          # mode alone. Restore the write bit on the merge root before
          # splicing; the existing `chmod -R u+w` at the end still makes
          # the whole tree writable for Cargo.
          chmod u+w $out/dracon-utilities
          rm -rf \
            $out/dracon-utilities/dracon-sync \
            $out/dracon-utilities/dracon-system \
            $out/dracon-utilities/dracon-warden
          cp -r ${draconSyncSrc} $out/dracon-utilities/dracon-sync
          cp -r ${draconSystemSrc} $out/dracon-utilities/dracon-system
          cp -r ${draconWardenSrc} $out/dracon-utilities/dracon-warden
          # Make writable for buildRustPackage (Cargo needs to write target/, .cargo/)
          chmod -R u+w $out
        '';

        # Shared native build inputs for crates that need C libraries
        nativeBuildDeps = [ pkgs.pkg-config pkgs.cmake ];
        buildDeps = [ pkgs.openssl pkgs.libssh2 ];
        # NOTE: libgit2 is NOT included here — libgit2-sys 0.16.x bundles
        # libgit2 1.7.x and nixpkgs ships 1.9.x, so we let it vendor its own.
        # libssh2-sys also vendors by default; set LIBSSH2_NO_VENDOR=1 only
        # if the nixpkgs version is compatible.

        # Common buildRustPackage arguments.
        # src points at the merged tree root; buildAndTestSubdir selects the crate.
        commonArgs = {
          src = mergedSrc;
          sourceRoot = "${mergedSrc.name}/dracon-utilities";
          cargoLock = {
            lockFile = ./Cargo.lock;
            # Path deps outside the source tree need their hashes provided.
            # Since we merged the sources, they're inside the tree now,
            # but Cargo.lock still references them by relative path.
            # We let buildRustPackage handle this via the merged src.
          };
          nativeBuildInputs = nativeBuildDeps;
          buildInputs = buildDeps;
          # The test suite creates temporary repositories and commits in
          # them; a commit needs an author, and the Nix sandbox has no
          # global git configuration. A global config FILE is the right
          # shape: a test that sets a LOCAL identity, or passes
          # `-c user.name=…`, still wins, while an environment variable
          # would outrank both and silently rewrite the identity the test
          # set up. The same configuration the CI jobs install.
          preBuild = ''
            mkdir -p "$TMPDIR/gitconfig"
            cat > "$TMPDIR/gitconfig/config" <<'EOF'
            [user]
                name = DraconDev
                email = dracsharp@gmail.com
            [init]
                defaultBranch = main
            EOF
            export GIT_CONFIG_GLOBAL="$TMPDIR/gitconfig/config"
          '';
        };

        # FIXED 2026-09-27 (audit F85): the three package versions were
        # hardcoded (0.1.5 / 0.2.0 / 0.1.1) and had drifted three orders
        # of magnitude from the crate manifests, so the default package
        # was literally named `dracon-utilities-0.1.5`. Read the version
        # from each Cargo.toml instead so it can never drift again.
        #
        # RE-READS ITS SOURCE 2026-09-27 (audit decision D1): the first
        # fix read `./dracon-sync/Cargo.toml` — a path INSIDE this repo.
        # The parent does not track the utility sources, so that path
        # exists only in a developer worktree that happens to hold live
        # checkouts. On a fresh clone `builtins.pathExists` is false and
        # the function silently fell back to a hardcoded string, which is
        # how `nix eval` came to report `dracon-utilities-0.113.85` while
        # the code it actually builds was 0.113.88 — the same drift F85
        # was raised to kill, reintroduced one level up and invisible on
        # the machine that reported the original bug.
        #
        # The `*-src` inputs are store paths that always exist at eval
        # time and carry the exact revision flake.lock pins, so the
        # version is read from the same source the build uses and cannot
        # disagree with it. The fallback now only guards a genuinely
        # malformed input.
        crateVersion = fallback: srcPath:
          let manifest = srcPath + "/Cargo.toml";
          in if builtins.pathExists manifest
             then (builtins.fromTOML (builtins.readFile manifest)).package.version
             else fallback;

      in {
        packages = {
          dracon-sync = pkgs.rustPlatform.buildRustPackage (commonArgs // {
            pname = "dracon-sync";
            version = crateVersion "0.115.0" draconSyncSrc;
            buildAndTestSubdir = "dracon-sync";
            cargoBuildFeatures = [ ];
            # CHANGED 2026-10-03 (audit R4-M-13): doCheck is ON — the old
            # `doCheck = false` ("some tests hang in the Nix sandbox")
            # was never re-verified, and a trial build passes 113 lib
            # tests with no hangs. The 12 skips below are the only
            # sandbox failures, all one root cause: they build
            # credentials from the AWS *published example* key, which
            # warden stores ciphertext in the repo — the sandbox
            # checks out the pinned rev with no smudge filter, so the
            # fixture key is `[DRACON_SECRET:...]` and validation
            # fails closed. They pass wherever the worktree is
            # smudged (notably the workspace `cargo test` CI job).
            # python3: the write-fence tests drive Python child processes.
            nativeCheckInputs = [ pkgs.git pkgs.openssh pkgs.python3 ];
            # Fixtures run with AMBIENT machine gitconfig by design
            # (test_helpers.rs: identity, init.defaultBranch) — the
            # sandbox has none, so seed a throwaway identity plus a
            # writable HOME (caches/state live under $HOME).
            preCheck = ''
              export HOME=$TMPDIR
              # Same trusted identity as preBuild, at the default path too:
              # helpers that clear GIT_* variables read $HOME/.gitconfig,
              # and an untrusted identity makes sync refuse to commit.
              cp "$GIT_CONFIG_GLOBAL" "$HOME/.gitconfig"
              # .cargo/config.toml points at target/debug; Nix builds the
              # helper under target/<triple>/release.
              export DRACON_EPOCH_TEST_HELPER="$(echo "$PWD"/target/*/release/dracon-sync)"
              test -x "$DRACON_EPOCH_TEST_HELPER"
              # ssh -F on a MISSING file is fatal (unlike the default
              # ~/.ssh/config); every ssh push passes -F
              # $HOME/.dracon/secrets/ssh/config, so seed an empty one.
              mkdir -p "$HOME/.dracon/secrets/ssh"
              touch "$HOME/.dracon/secrets/ssh/config"
            '';
            checkFlags = [
              "--test-threads=1"
              "--skip" "storage_core::s3::http::tests::actual_http_corruption_and_provider_errors_produce_no_receipt_or_secret"
              "--skip" "storage_core::s3::http::tests::actual_http_creation_and_existing_object_require_signed_readback"
              "--skip" "storage_core::s3::http::tests::aws_published_get_and_put_signatures_match"
              "--skip" "storage_core::s3::http::tests::capability_probe_checks_competing_creates_and_preserved_conflicting_bytes"
              "--skip" "storage_core::s3::http::tests::capability_probe_refuses_double_create_success_and_false_refusal"
              "--skip" "storage_core::s3::http::tests::capability_probe_refuses_overwrite_and_corrupt_or_partial_readback"
              "--skip" "storage_core::s3::http::tests::endpoints_credentials_and_namespace_fail_closed_without_echoing_input"
              "--skip" "storage_core::s3::http::tests::missing_and_wrong_length_objects_fail_before_publication"
              "--skip" "storage_core::s3::http::tests::redirects_are_not_followed_and_partial_or_encoded_bodies_are_rejected"
              "--skip" "storage_core::s3::http::tests::session_credentials_are_sent_signed_and_expiration_is_checked_per_request"
              "--skip" "storage_core::s3::http::tests::verified_write_scope_expiration_refuses_before_provider_contact"
              "--skip" "storage_core::s3::http::tests::whole_response_deadline_cannot_be_extended_by_trickled_bytes"
              # daemon_repo() measures the LIVE checkout's git objects
              # (walks up from CARGO_MANIFEST_DIR to .git); the sandbox
              # source tree has no .git, so measurement fails closed
              # (u64::MAX) and the guard trips. Unfixable in-sandbox.
              "--skip" "git::github_pack_tests::async_wrapper_matches_sync_verdict"
              "--skip" "git::github_pack_tests::pushed_branch_size_is_reported_for_small_repo"
              "--skip" "git::github_pack_tests::small_repo_is_not_too_big_for_github"
              # Coupled to warden auto-harden dirtying the fixture repo:
              # with a real $HOME/policy, harden writes attributes, the
              # third sync commits and the shield maps to PushPaused;
              # with a bare $HOME, harden fails (policy not found), the
              # tree stays clean and the no-commit branch maps the same
              # shield to NothingToDo. Same shield, different label.
              "--skip" "sync::tests::test_forge_incident_declares_and_shields"
              # These assert that a finished epoch deletes its spool. That
              # needs proof from a systemd USER manager that no producer is
              # left; the sandbox has none, so the daemon correctly keeps
              # the spool. The workspace `cargo test` CI job covers them.
              "--skip" "sync::staged_epoch::tests::empty_candidate_does_not_install_or_require_foreign_index_admission"
              "--skip" "sync::staged_epoch::tests::failing_post_commit_freshness_hook_is_advisory_after_publication"
              "--skip" "sync::staged_epoch::tests::published_epoch_deadline_is_pending_not_a_failed_commit"
              "--skip" "sync::staged_epoch::tests::published_epoch_releases_its_spool_and_unpublished_release_requires_proof"
              "--skip" "sync::staged_epoch::tests::unpublished_epoch_releases_its_spool_when_contents_are_provably_stored"
            ];
          });

          dracon-system = pkgs.rustPlatform.buildRustPackage (commonArgs // {
            pname = "dracon-system";
            version = crateVersion "0.112.55" draconSystemSrc;
            buildAndTestSubdir = "dracon-system";
            nativeCheckInputs = [ pkgs.git pkgs.procps ];
            # Storage-cleanup fixtures deliberately write under $HOME (the
            # home-artifact protection paths are the behavior under test),
            # but the sandbox's HOME=/homeless-shelter is read-only.
            # Same pattern as dracon-sync above: point HOME at the writable
            # build tmp. It stays OUTSIDE /tmp, so the "home must not be a
            # tmp root" assertions keep their meaning.
            preCheck = ''
              export HOME=$TMPDIR
              mkdir -p "$HOME"
            '';
            checkFlags = [
              "--test-threads=1"
              # Skip tests that require D-Bus (no D-Bus in Nix sandbox)
              "--skip" "guard_report_completes_for_ok_disk"
              # REMOVED 2026-10-09 (audit D7 follow-up): eight `--skip`
              # filters added 2026-09-27 (decision D1) for tests that
              # "assert the HOST filesystem layout of /tmp and $HOME" —
              # inside the sandbox `std::env::temp_dir()` is /build/...
              # rather than /tmp, so the containment check under test
              # refused its own fixture. The tests themselves are now
              # environment-independent (they create guard-facing roots
              # under /tmp, and `relative_policy_paths_resolve_against_home`
              # resolves against the runtime $HOME instead of a
              # hardcoded operator path), so the real coverage runs in
              # the Nix build again instead of being skipped in the one
              # job that actually exercises the packaged tree.
              # procps above provides the `ps` binary the cleanup guards
              # fail-closed against — without it the storage-cleanup
              # tests error with ENOENT for reasons unrelated to their
              # assertions.
            ];
          });

          dracon-warden = pkgs.rustPlatform.buildRustPackage (commonArgs // {
            pname = "dracon-warden";
            version = crateVersion "0.113.22" draconWardenSrc;
            buildAndTestSubdir = "dracon-warden";
            # Warden doesn't need openssl/libgit2/libssh2, but they're
            # harmless to include via the shared commonArgs.
            # python3: the pre-push hook masks ciphertext with it, and the
            # fail-closed and write-fence tests run Python directly.
            nativeCheckInputs = [ pkgs.git pkgs.python3 ];
            # REMOVED 2026-10-03 (audit R4-M-13): the
            # `--skip filter_clean_encrypts_content_with_secret_marker`
            # dated to the 0.1.1 public-release commit with no recorded
            # reason; the test passes in the sandbox today (verified by
            # building with the skip removed), so the skip was stale.
            # The same build exposed the real sandbox breakage — two
            # test git-wrappers exec'ing /usr/bin/env, which the
            # sandbox lacks — fixed in tests.rs (`VAR=val exec`).
            checkFlags = [ "--test-threads=1" ];
          });

          # All three binaries in one derivation
          default = pkgs.symlinkJoin {
            # FIXED 2026-10-08 (audit F110): the meta-package name derived
            # its version from dracon-sync alone, so the console reported
            # `dracon-utilities-0.113.93` for a build that also contained
            # system 0.112.44 and warden 0.113.15. A single sync version
            # cannot speak for the merged set; the unversioned name is
            # accurate for a meta-package wrapping three independent
            # versions (per-tool versions stay on the individual packages).
            name = "dracon-utilities";
            paths = with self.packages.${system}; [
              dracon-sync
              dracon-system
              dracon-warden
            ];
          };
        };

        devShells.default = pkgs.mkShell {
          nativeBuildInputs = nativeBuildDeps ++ (with pkgs; [
            # Rust toolchain (use rustup or your preferred method)
            cargo
            rustc
            rustfmt
            clippy
            rust-analyzer

            # Nix tooling
            nixfmt

            # Runtime deps for testing
            git
          ]);

          buildInputs = buildDeps;

          shellHook = ''
            echo "Dracon Utilities dev shell loaded"
          '';
        };
      }
    ) // {
      # Home Manager module for declarative systemd user services.  Nix's
      # generic `flake check` does not recognize the Home Manager convention
      # `homeManagerModules`; scripts/check-flake.sh validates the flake while
      # explicitly filtering that known, non-functional warning.
      homeManagerModules.dracon = { config, lib, pkgs, ... }:
        with lib;
        let
          cfg = config.services.dracon;
          draconPkgs = self.packages.${pkgs.system};
          # The guard's POLICY, rendered from the pinned source's example
          # policy plus the knob values this module declares.
          #
          # The example documents every knob and carries the five this goal
          # added COMMENTED OUT, so appending real assignments adds them
          # without duplicating a key. Any UNCOMMENTED assignment for a key
          # this module writes is dropped first: a duplicate key is invalid
          # TOML, and the guard refuses to start on a malformed policy
          # (EX_CONFIG), so the render must not depend on how the pinned
          # example happens to be spelled today.
          #
          # `builtins.toFile` puts the result straight into the store, so
          # the rendered content can also be READ back at evaluation time —
          # which is what scripts/check-flake.sh asserts.
          guardPolicy = builtins.toFile "dracon-system-policy.toml" (
            let
              exampleLines = lib.splitString "\n" (builtins.readFile "${draconSystemSrc}/dracon-system.example.toml");
              overriddenKeys = builtins.attrNames cfg.system.policy;
              # An UNCOMMENTED assignment for a key this module writes would
              # become a DUPLICATE key — invalid TOML, and the guard refuses
              # to start on a malformed policy (EX_CONFIG). The example
              # carries these knobs commented out, but the render must not
              # depend on how the pinned example happens to be spelled.
              # NOTE: `builtins.match` matches the WHOLE string, so the
              # pattern has to cover the rest of the line ("=.*$"). A
              # pattern that stops at the "=" would never match anything.
              isOverridden = line:
                builtins.any
                  (name: builtins.match "^[ ]*${name}[ ]*=.*$" line != null)
                  overriddenKeys;
              stripped = lib.filter (line: if isOverridden line then false else true) exampleLines;
              # The knobs belong to the [guard] TABLE. Appending them at the
              # end of the file would drop them into whatever table happens
              # to be last, so they are placed directly under the header.
              headerIndex = lib.lists.findFirstIndex (line: lib.trim line == "[guard]") (-1) stripped;
              moduleLines = [
                "# --- values declared by the NixOS operator module ---"
                "# (services.dracon.system.policy). They MUST match the crate's"
                "# policy defaults; scripts/check-guard-knob-parity.sh asserts it."
              ] ++ lib.mapAttrsToList (name: value: "${name} = ${toString value}") cfg.system.policy;
              placed =
                if headerIndex < 0 then
                  throw "the pinned dracon-system example policy has no [guard] table — the NixOS module cannot place the guard's policy knobs"
                else
                  lib.take headerIndex stripped
                  ++ [ "[guard]" ]
                  ++ moduleLines
                  ++ lib.drop (headerIndex + 1) stripped;
            in
              builtins.concatStringsSep "\n" placed + "\n"
          );
        in {
          options.services.dracon = {
            sync.enable = mkEnableOption "dracon-sync daemon (git sync automation)";
            system.enable = mkEnableOption "dracon-system guard daemon (disk/process protection)";
            # No warden.enable: dracon-warden has no daemon — enforcement is via
            # git hooks (dracon-warden setup-hooks --global). A warden systemd
            # unit would ExecStart a nonexistent subcommand (removed 2026-09-09).

            sync.package = mkOption {
              type = types.package;
              default = draconPkgs.dracon-sync;
              description = "dracon-sync package to use";
            };
            system.package = mkOption {
              type = types.package;
              default = draconPkgs.dracon-system;
              description = "dracon-system package to use";
            };
            # The guard's POLICY knobs, declared by the NixOS operator module.
            #
            # The policy FILE is the operator's own
            # (~/.dracon/utilities/system/dracon-system.toml). The module
            # declares the knob values a Nix install is guaranteed to get,
            # and it does NOT write the operator's file unless
            # `system.managePolicy` is enabled: a module that silently
            # overwrote that file would be the very drift class this repo's
            # parity checks exist to catch.
            #
            # The values below are the crate's own defaults, which is exactly
            # what a Nix install runs when no policy file exists — so the
            # declaration is truthful whether or not the file is managed.
            # The key names are the TOML knob names VERBATIM, so a grep-based
            # parity check can compare this source with the crate's defaults
            # and the live policy without a translation table.
            system.policy = mkOption {
              # The knobs are typed by their TOML VALUE: most are unsigned
              # integers, but a few are booleans (the guard's on/off
              # switches). The type is the union, so a boolean knob can be
              # declared here without being rejected by the evaluator.
              type = types.attrsOf (types.oneOf [ types.ints.unsigned types.bool ]);
              default = {
                tmp_large_entry_bytes = 1073741824;
                tmp_large_min_age_hours = 2;
                tmp_scratch_warn_gib = 20;
                cleanup_command_timeout_secs = 300;
                forgotten_orphan_footprint_mb = 2048;
                forgotten_orphan_tree_footprint_mb = 256;
                reclaim_reaped_browser_profiles = true;
              };
              description = "dracon-system guard policy knobs (TOML key names, crate defaults)";
            };
            system.managePolicy = mkOption {
              type = types.bool;
              default = false;
              description = "Write the guard's policy file from services.dracon.system.policy; overwrites the operator's own file";
            };
            # No warden.package: with no warden service, the binary comes from
            # the dracon-warden package directly (nix build .#dracon-warden).

            sync.policyPath = mkOption {
              type = types.str;
              default = "%h/.dracon/utilities/sync/dracon-sync.toml";
              description = "Path to dracon-sync policy file";
            };
          };

          config = {
            # --- dracon-sync ---
            # Parity contract (audit H2, 2026-10-02): this Nix unit must
            # match dracon-sync/dracon-sync.service property-for-property
            # except ExecStart (store path vs ~/.local/bin). Drift here
            # previously shipped CPUQuota=15% (measured classifier
            # starvation) and Restart=on-failure to Nix installs.
            # scripts/check-flake.sh asserts the security-relevant
            # properties below; update it with any intentional change.
            systemd.user.services.dracon-sync = mkIf cfg.sync.enable {
              Unit = {
                Description = "Dracon Sync (deterministic sync runtime)";
                Documentation = "https://github.com/DraconDev/dracon-utilities";
                After = [ "default.target" ];
              };
              Service = {
                Type = "simple";
                StandardOutput = "journal";
                StandardError = "journal";
                Environment = [
                  "PATH=%h/.local/bin:/run/wrappers/bin:%h/.local/share/flatpak/exports/bin:/var/lib/flatpak/exports/bin:%h/.nix-profile/bin:/nix/profile/bin:%h/.local/state/nix/profile/bin:/etc/profiles/per-user/%u/bin:/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin"
                  "DRACON_SYNC_POLICY=${cfg.sync.policyPath}"
                  "GIT_TERMINAL_PROMPT=0"
                ];
                PassEnvironment = [ "SSH_AUTH_SOCK" ];
                ExecStartPre = "-/run/current-system/sw/bin/pkill -x -f \"dracon-git pulse\"";
                ExecStart = "${cfg.sync.package}/bin/dracon-sync daemon";
                Restart = "always";
                RestartSec = "5";
                RestartPreventExitStatus = "2 78";
                Nice = "10";
                CPUQuota = "100%";
                MemoryHigh = "768M";
                MemoryMax = "2G";
                TasksMax = "512";
                NoNewPrivileges = true;
                ProtectSystem = "strict";
                ProtectHome = "read-only";
                ReadWritePaths = [ "%h/.dracon" "%h/Dev" "%h/.local/state/dracon" "%h/.ssh" ];
                PrivateTmp = true;
                PrivateDevices = true;
                ProtectKernelTunables = true;
                ProtectKernelLogs = true;
                ProtectClock = true;
                ProtectHostname = true;
                ProtectControlGroups = true;
                LockPersonality = true;
                # NO MemoryDenyWriteExecute: mirrors the shipped unit —
                # the daemon honors repo pre-push hooks, whose JIT
                # runtimes (node/V8) need PROT_EXEC (2026-10-02
                # fleet-wide push-stuck incident). Hook helpers inherit
                # the whole sandbox below and cannot relax it (audit M7):
                # helpers needing blocked calls fail with EPERM.
                RestrictRealtime = true;
                RestrictSUIDSGID = true;
                RemoveIPC = true;
                CapabilityBoundingSet = "";
                RestrictNamespaces = true;
                SystemCallFilter = "@system-service";
                SystemCallErrorNumber = "EPERM";
              };
              Install = {
                WantedBy = [ "default.target" ];
              };
            };

            # --- dracon-system ---
            # Parity contract (audit H1, 2026-10-02): this Nix unit must
            # match dracon-system/dracon-system-guard.service
            # property-for-property except ExecStart (store path vs
            # ~/.local/bin). Drift here previously shipped
            # ReadWritePaths without '-' prefixes (systemd refuses to
            # start when an entry is absent) and without the
            # nix-profile/stash/cold roots, no ExecReload,
            # no CAP_SYS_NICE, and no sandbox.
            # scripts/check-flake.sh asserts the security-relevant
            # properties below; update it with any intentional change.
            systemd.user.services.dracon-system-guard = mkIf cfg.system.enable {
              Unit = {
                Description = "Dracon System Guard - Proactive disk space monitoring and cleanup";
                Documentation = "https://github.com/DraconDev/dracon-utilities";
                After = [ "network.target" ];
                # ADDED 2026-11-14: starting the guard re-arms its watchdog timer
                # (match dracon-system/dracon-system-guard.service).
                Wants = [ "dracon-system-guard-watchdog.timer" ];
              };
              Service = {
                Type = "simple";
                StandardOutput = "journal";
                StandardError = "journal";
                Environment = [
                  "PATH=%h/.local/bin:/run/wrappers/bin:%h/.local/share/flatpak/exports/bin:/var/lib/flatpak/exports/bin:%h/.nix-profile/bin:/nix/profile/bin:%h/.local/state/nix/profile/bin:/etc/profiles/per-user/%u/bin:/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin"
                ];
                ExecStart = "${cfg.system.package}/bin/dracon-system guard daemon";
                ExecReload = "/bin/sh -c 'kill -HUP $MAINPID'";
                # Keep intentionally relative policy paths stable for the user service.
                WorkingDirectory = "%h";
                # A disabled policy exits cleanly; only failures/crashes restart.
                Restart = "on-failure";
                RestartSec = "10";
                # 78 = EX_CONFIG for malformed/unreadable startup policy; 2 = usage.
                RestartPreventExitStatus = "2 78";
                # CHANGED 2026-11-14: match dracon-system/dracon-system-guard.service.
                MemoryHigh = "256M";
                MemoryMax = "1G";
                CPUQuota = "20%";
                TasksMax = "64";
                NoNewPrivileges = true;
                ProtectSystem = "strict";
                ProtectHome = "read-only";
                # clean_tmp targets the host /tmp; keep the service sandboxed
                # elsewhere while granting only this required write path.
                # '-' prefixes mirror the shipped unit: systemd refuses to
                # start when a non-prefixed entry is absent, so optional
                # roots must not block startup (verified live, 2026-10-01).
                ReadWritePaths = [ "%h/.dracon" "%h/.local/state/dracon" "%h/.local/share" "-%h/Dev" "-%h/.local/share/Trash" "-%h/.cargo" "-%h/.cache" "-%h/.npm" "-%h/.local/state/nix" "/tmp" "-/mnt/data/stash" "-/mnt/data/cold" ];
                PrivateTmp = false;
                PrivateDevices = true;
                ProtectKernelTunables = true;
                ProtectKernelLogs = true;
                ProtectClock = true;
                ProtectHostname = true;
                ProtectControlGroups = true;
                LockPersonality = true;
                MemoryDenyWriteExecute = true;
                RestrictRealtime = true;
                RestrictSUIDSGID = true;
                RemoveIPC = true;
                AmbientCapabilities = "CAP_SYS_NICE";
                CapabilityBoundingSet = "CAP_SYS_NICE";
                RestrictNamespaces = true;
                SystemCallFilter = "@system-service";
                SystemCallErrorNumber = "EPERM";
              };
              Install = {
                WantedBy = [ "default.target" ];
              };
            };

            # No dracon-warden service: warden has no daemon subcommand —
            # enforcement is via git hooks (dracon-warden setup-hooks --global).

            # --- watchdog timers (audit M8, 2026-10-02) ---
            # The timers were live-only, so Nix installs silently lacked
            # restart-if-stopped and freeze auto-clear. Mirror of the
            # shipped units in dracon-sync/ + dracon-system/ (services,
            # timers, and the notify scripts they exec).
            systemd.user.services.dracon-sync-watchdog = mkIf cfg.sync.enable {
              Unit = {
                Description = "Dracon sync watchdog (restart daemon if stopped)";
                Documentation = "https://github.com/DraconDev/dracon-utilities";
                After = [ "timers.target" ];
              };
              Service = {
                Type = "oneshot";
                ExecStart = "%h/.dracon/sync-notify/dracon-sync-watchdog.sh";
                TimeoutStartSec = "15";
                StandardOutput = "journal";
                StandardError = "journal";
              };
            };
            systemd.user.timers.dracon-sync-watchdog = mkIf cfg.sync.enable {
              Unit = {
                Description = "Run dracon-sync-watchdog.service every 2 minutes";
                Documentation = "https://github.com/DraconDev/dracon-utilities";
              };
              Timer = {
                OnBootSec = "2min";
                OnUnitActiveSec = "2min";
                RandomizedDelaySec = "30";
                AccuracySec = "1s";
              };
              Install = { WantedBy = [ "timers.target" ]; };
            };
            systemd.user.services.dracon-freeze-watchdog = mkIf cfg.sync.enable {
              Unit = {
                Description = "Dracon freeze watchdog (warn/auto-clear forgotten pause)";
                Documentation = "https://github.com/DraconDev/dracon-utilities";
                After = [ "timers.target" ];
              };
              Service = {
                Type = "oneshot";
                ExecStart = "%h/.dracon/sync-notify/dracon-freeze-watchdog.sh";
                TimeoutStartSec = "10";
                StandardOutput = "journal";
                StandardError = "journal";
              };
            };
            systemd.user.timers.dracon-freeze-watchdog = mkIf cfg.sync.enable {
              Unit = {
                Description = "Run dracon-freeze-watchdog every 2 minutes";
                Documentation = "https://github.com/DraconDev/dracon-utilities";
              };
              Timer = {
                OnBootSec = "2min";
                OnUnitActiveSec = "2min";
                RandomizedDelaySec = "15";
                AccuracySec = "1s";
              };
              Install = { WantedBy = [ "timers.target" ]; };
            };
            systemd.user.services.dracon-system-guard-watchdog = mkIf cfg.system.enable {
              Unit = {
                Description = "Dracon system guard watchdog (restart daemon if stopped)";
                Documentation = "https://github.com/DraconDev/dracon-utilities";
                After = [ "timers.target" ];
              };
              Service = {
                Type = "oneshot";
                ExecStart = "%h/.dracon/system-notify/dracon-system-guard-watchdog.sh";
                TimeoutStartSec = "15";
                StandardOutput = "journal";
                StandardError = "journal";
              };
            };
            systemd.user.timers.dracon-system-guard-watchdog = mkIf cfg.system.enable {
              Unit = {
                Description = "Run dracon-system-guard-watchdog.service every 2 minutes";
                Documentation = "https://github.com/DraconDev/dracon-utilities";
              };
              Timer = {
                OnBootSec = "2min";
                OnUnitActiveSec = "2min";
                RandomizedDelaySec = "30";
                AccuracySec = "1s";
              };
              Install = { WantedBy = [ "timers.target" ]; };
            };
            # The oneshot services above exec these scripts; provision them
            # so a pure-Nix install does not ship timers pointing at
            # missing files.
            # FIXED 2026-10-03 (audit R3-H1): these MUST come from the
            # pinned `*-src` inputs, not `${self}` — the utility dirs are
            # gitignored nested clones, so git-filtered `self` has no
            # utility source and every Nix install failed at generation
            # build. scripts/check-flake.sh asserts `.source` existence.
            home.file.".dracon/sync-notify/dracon-sync-watchdog.sh" = mkIf cfg.sync.enable {
              source = "${draconSyncSrc}/scripts/dracon-sync-watchdog.sh";
              executable = true;
            };
            home.file.".dracon/sync-notify/dracon-freeze-watchdog.sh" = mkIf cfg.sync.enable {
              source = "${draconSyncSrc}/scripts/dracon-freeze-watchdog.sh";
              executable = true;
            };
            home.file.".dracon/system-notify/dracon-system-guard-watchdog.sh" = mkIf cfg.system.enable {
              source = "${draconSystemSrc}/scripts/dracon-system-guard-watchdog.sh";
              executable = true;
            };
            # The guard's policy file. OFF by default: the policy is the
            # OPERATOR's own file, and a module that overwrote it silently
            # would be the drift class this repo's parity checks exist to
            # catch. Enable it to have the module materialise the policy
            # from services.dracon.system.policy (the pinned example plus the
            # module's own knob values).
            home.file.".dracon/utilities/system/dracon-system.toml" = mkIf (cfg.system.enable && cfg.system.managePolicy) {
              source = guardPolicy;
            };
          };
        };
    };
}
