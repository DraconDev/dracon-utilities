# License MIT audit evidence — 2026-12-10

Evidence for the fleet-wide AGPL-3.0-only → MIT migration (strategy:
`docs/design/license-strategy-mit-2026-12-09.md`). Detection method: GitHub
REST `GET /repos/{owner}/{repo}/license` → `license.spdx_id`, re-run after
the 2026-12-10 fix pass for the four utility MIT releases.

## The 373 updated remote-only repos — enumerated

All 373 detect as MIT (0 regressions):

1. `DraconDev/.dracon` — MIT
2. `DraconDev/100-days-of-code-Python` — MIT
3. `DraconDev/Amazon-easyshop-filter-scraper` — MIT
4. `DraconDev/Blog` — MIT
5. `DraconDev/DraconDev-private` — MIT
6. `DraconDev/FCC-Free-Code-Camp-Challenges` — MIT
7. `DraconDev/FCC-Projects` — MIT
8. `DraconDev/FaceDetectionWithFirebase` — MIT
9. `DraconDev/FirebaseAuth-Context-Router` — MIT
10. `DraconDev/Junk-Runner` — MIT
11. `DraconDev/Junk-Runner-bevy` — MIT
12. `DraconDev/Kokoros` — MIT
13. `DraconDev/Learn-React` — MIT
14. `DraconDev/Nadaga-Burger-Builder-2.0` — MIT
15. `DraconDev/Pandas` — MIT
16. `DraconDev/Practice` — MIT
17. `DraconDev/PriceCompareSite` — MIT
18. `DraconDev/Remi` — MIT
19. `DraconDev/RoboCardsUpdated` — MIT
20. `DraconDev/Robofriends` — MIT
21. `DraconDev/SamAI` — MIT
22. `DraconDev/Search-Ace-Hide-Highlight-Results` — MIT
23. `DraconDev/Tentacles_Extension` — MIT
24. `DraconDev/TraderApp_NextJS_MaterialUI_TypeScript` — MIT
25. `DraconDev/_shimprobe` — MIT
26. `DraconDev/ace` — MIT
27. `DraconDev/advanced-routing` — MIT
28. `DraconDev/ai-api-python-huggingface` — MIT
29. `DraconDev/ai-ats` — MIT
30. `DraconDev/ai-auto-repo-rot-scanner-todo-agent` — MIT
31. `DraconDev/ai-chat-toolkit` — MIT
32. `DraconDev/ai-gui-auto-video-editor` — MIT
33. `DraconDev/ai-vid-editor` — MIT
34. `DraconDev/amazon-clone` — MIT
35. `DraconDev/amazon_price_checker` — MIT
36. `DraconDev/api-debugger` — MIT
37. `DraconDev/app` — MIT
38. `DraconDev/aud-pol-tmp` — MIT
39. `DraconDev/aud-vis` — MIT
40. `DraconDev/audit-mirror-r6` — MIT
41. `DraconDev/audit-mutant-A` — MIT
42. `DraconDev/audit-mutant-B` — MIT
43. `DraconDev/audit-mutant-C` — MIT
44. `DraconDev/audit-rerun` — MIT
45. `DraconDev/auth-ms` — MIT
46. `DraconDev/auth-ms-front` — MIT
47. `DraconDev/auto-cleaner` — MIT
48. `DraconDev/auto-form-filler` — MIT
49. `DraconDev/auto-import-rust` — MIT
50. `DraconDev/avid` — MIT
51. `DraconDev/axum-gemini-api` — MIT
52. `DraconDev/azumi` — MIT
53. `DraconDev/azumi-live-ssr-framework` — MIT
54. `DraconDev/azumi-starter` — MIT
55. `DraconDev/basic-redux-toolkit-with-react` — MIT
56. `DraconDev/basic-typescript-context` — MIT
57. `DraconDev/bookmarks-new-tab` — MIT
58. `DraconDev/bot-blog` — MIT
59. `DraconDev/botblog-back` — MIT
60. `DraconDev/brics` — MIT
61. `DraconDev/bun-stripe-basic` — MIT
62. `DraconDev/burger-builder` — MIT
63. `DraconDev/calmweb` — MIT
64. `DraconDev/cerberus-auth-ms` — MIT
65. `DraconDev/chrome-auto-fullscreen` — MIT
66. `DraconDev/chrome-extension-tech-stack-and-init` — MIT
67. `DraconDev/cinematic-pages-cooler-presentations` — MIT
68. `DraconDev/complete-react-course` — MIT
69. `DraconDev/complex_dummy` — MIT
70. `DraconDev/conc-a` — MIT
71. `DraconDev/conc-b` — MIT
72. `DraconDev/cortex` — MIT
73. `DraconDev/css-animations` — MIT
74. `DraconDev/css-peek-pro` — MIT
75. `DraconDev/custom-history` — MIT
76. `DraconDev/de-addict` — MIT
77. `DraconDev/de-addict-chrome-extension` — MIT
78. `DraconDev/deaddict` — MIT
79. `DraconDev/demo` — MIT
80. `DraconDev/demon-deploy` — MIT
81. `DraconDev/demon-ext` — MIT
82. `DraconDev/demon-git-stand` — MIT
83. `DraconDev/demon-leg` — MIT
84. `DraconDev/demon-legacy` — MIT
85. `DraconDev/demon-suite` — MIT
86. `DraconDev/demon-workplace` — MIT
87. `DraconDev/demon-wp` — MIT
88. `DraconDev/derpnews` — MIT
89. `DraconDev/dotenvx-test` — MIT
90. `DraconDev/dracon-agent` — MIT
91. `DraconDev/dracon-ai-daemon` — MIT
92. `DraconDev/dracon-ai-directory` — MIT
93. `DraconDev/dracon-ai-gateway-service` — MIT
94. `DraconDev/dracon-ai-lib` — MIT
95. `DraconDev/dracon-apis` — MIT
96. `DraconDev/dracon-auth-daemon` — MIT
97. `DraconDev/dracon-auth-service` — MIT
98. `DraconDev/dracon-billing-daemon` — MIT
99. `DraconDev/dracon-billing-service` — MIT
100. `DraconDev/dracon-bucket-daemon` — MIT
101. `DraconDev/dracon-bucket-service` — MIT
102. `DraconDev/dracon-code` — MIT
103. `DraconDev/dracon-core` — MIT
104. `DraconDev/dracon-demons` — MIT
105. `DraconDev/dracon-diles` — MIT
106. `DraconDev/dracon-director` — MIT
107. `DraconDev/dracon-email-daemon` — MIT
108. `DraconDev/dracon-email-service` — MIT
109. `DraconDev/dracon-files` — MIT
110. `DraconDev/dracon-git` — MIT
111. `DraconDev/dracon-home-repo` — MIT
112. `DraconDev/dracon-homepage` — MIT
113. `DraconDev/dracon-homepage-legacy` — MIT
114. `DraconDev/dracon-libs` — MIT
115. `DraconDev/dracon-libs-l3` — MIT
116. `DraconDev/dracon-libs-legacy` — MIT
117. `DraconDev/dracon-litestream-daemon` — MIT
118. `DraconDev/dracon-log` — MIT
119. `DraconDev/dracon-nixos-auto-box` — MIT
120. `DraconDev/dracon-platform-v2` — MIT
121. `DraconDev/dracon-platformer` — MIT
122. `DraconDev/dracon-private-services` — MIT
123. `DraconDev/dracon-releaser` — MIT
124. `DraconDev/dracon-rust-ui` — MIT
125. `DraconDev/dracon-security` — MIT
126. `DraconDev/dracon-services` — MIT
127. `DraconDev/dracon-spark` — MIT
128. `DraconDev/dracon-spark-and-director` — MIT
129. `DraconDev/dracon-spark-recipes` — MIT
130. `DraconDev/dracon-sync-auto-push-test-20260814002650` — MIT
131. `DraconDev/dracon-terminal-engine` — MIT
132. `DraconDev/dracon-utilities-legacy` — MIT
133. `DraconDev/dracondev-privacy-linkedinapply` — MIT
134. `DraconDev/dummy-site-nixos` — MIT
135. `DraconDev/dummy3` — MIT
136. `DraconDev/easykeys` — MIT
137. `DraconDev/ecommerce-store` — MIT
138. `DraconDev/empire` — MIT
139. `DraconDev/eve` — MIT
140. `DraconDev/face-recognition` — MIT
141. `DraconDev/falsify-drop` — MIT
142. `DraconDev/falsify-fix` — MIT
143. `DraconDev/falsify-harmless` — MIT
144. `DraconDev/falsify-meta` — MIT
145. `DraconDev/falsify-mutA` — MIT
146. `DraconDev/falsify-mutB` — MIT
147. `DraconDev/falsify-order` — MIT
148. `DraconDev/fastapi-starter-with-venv-on-vercel` — MIT
149. `DraconDev/fleetmaster` — MIT
150. `DraconDev/forge-evict-proof` — MIT
151. `DraconDev/forge-evict-proof2` — MIT
152. `DraconDev/freelance-pro` — MIT
153. `DraconDev/freeport` — MIT
154. `DraconDev/gcp-fullstack` — MIT
155. `DraconDev/git-ai-committer` — MIT
156. `DraconDev/git-seal` — MIT
157. `DraconDev/go-api-ai-messages` — MIT
158. `DraconDev/go-auth-ex` — MIT
159. `DraconDev/go-backend-example` — MIT
160. `DraconDev/go-cloud-cicd-ex` — MIT
161. `DraconDev/go-ecom-backend` — MIT
162. `DraconDev/go-gin-example` — MIT
163. `DraconDev/go-hello` — MIT
164. `DraconDev/go-hello-cloud` — MIT
165. `DraconDev/go-love-match` — MIT
166. `DraconDev/go-stripe-ms` — MIT
167. `DraconDev/go-templ-htmx-ex` — MIT
168. `DraconDev/go-todo` — MIT
169. `DraconDev/go-todo-htmx-example` — MIT
170. `DraconDev/go-todo-rest-api-example` — MIT
171. `DraconDev/goprac` — MIT
172. `DraconDev/graphql-simple-example` — MIT
173. `DraconDev/grpc` — MIT
174. `DraconDev/guess-us-states-on-map` — MIT
175. `DraconDev/gumroad-like` — MIT
176. `DraconDev/hegemon` — MIT
177. `DraconDev/hello` — MIT
178. `DraconDev/hello-api` — MIT
179. `DraconDev/hello-dummy` — MIT
180. `DraconDev/hello-start` — MIT
181. `DraconDev/hello-world-axum` — MIT
182. `DraconDev/hello-world-rust-axum` — MIT
183. `DraconDev/hello-world-rust-axum-new` — MIT
184. `DraconDev/hermes` — MIT
185. `DraconDev/hide-env` — MIT
186. `DraconDev/homepage` — MIT
187. `DraconDev/hosted-webdriver` — MIT
188. `DraconDev/java-book3` — MIT
189. `DraconDev/java-bookstore` — MIT
190. `DraconDev/java-demo` — MIT
191. `DraconDev/java-restful` — MIT
192. `DraconDev/java-simple-app` — MIT
193. `DraconDev/job-board` — MIT
194. `DraconDev/job_auto_applier` — MIT
195. `DraconDev/junk-runner-tauri` — MIT
196. `DraconDev/kami` — MIT
197. `DraconDev/killcore` — MIT
198. `DraconDev/kirimase-example` — MIT
199. `DraconDev/kittentts-showcase` — MIT
200. `DraconDev/kokoros-api` — MIT
201. `DraconDev/learn-hooks` — MIT
202. `DraconDev/legacy-fat-demon` — MIT
203. `DraconDev/leptos-prac` — MIT
204. `DraconDev/lesson-react-query` — MIT
205. `DraconDev/lesson-react-recoil` — MIT
206. `DraconDev/linkedin-auto-job-apply-extension-removed-from-store` — MIT
207. `DraconDev/linkedin-autoapply` — MIT
208. `DraconDev/linkedin-autoapply-pro` — MIT
209. `DraconDev/linkedin_auto_apply_local` — MIT
210. `DraconDev/linklist` — MIT
211. `DraconDev/live` — MIT
212. `DraconDev/live-reload-pro` — MIT
213. `DraconDev/login-google` — MIT
214. `DraconDev/memory-palace-fm` — MIT
215. `DraconDev/mern-project` — MIT
216. `DraconDev/mern_ecommerce` — MIT
217. `DraconDev/monster-minecraft` — MIT
218. `DraconDev/movie-site` — MIT
219. `DraconDev/msgtest-scratch` — MIT
220. `DraconDev/music-automator` — MIT
221. `DraconDev/my-project` — MIT
222. `DraconDev/my-repo` — MIT
223. `DraconDev/new_rusti` — MIT
224. `DraconDev/next-app-react-query-example` — MIT
225. `DraconDev/next-auth-14-all-basic-functionality` — MIT
226. `DraconDev/next-css-playground` — MIT
227. `DraconDev/next-ecommerce` — MIT
228. `DraconDev/next-jotai-example` — MIT
229. `DraconDev/next-js-dark-mode` — MIT
230. `DraconDev/next-markdown` — MIT
231. `DraconDev/next-media-connection-map` — MIT
232. `DraconDev/next-new-tab-extension` — MIT
233. `DraconDev/next-page-stripe-example` — MIT
234. `DraconDev/next-portfolio` — MIT
235. `DraconDev/next-practice` — MIT
236. `DraconDev/next-prisma-example` — MIT
237. `DraconDev/next-quill-example` — MIT
238. `DraconDev/next-rtk-redux-toolkit-example` — MIT
239. `DraconDev/next-stripe-example` — MIT
240. `DraconDev/next-tailwind-playwright-base` — MIT
241. `DraconDev/next-ui-libs-experiment` — MIT
242. `DraconDev/next-work-board` — MIT
243. `DraconDev/next-workboard` — MIT
244. `DraconDev/nextjs` — MIT
245. `DraconDev/nextjs-app-router-with-jotai` — MIT
246. `DraconDev/nextjs-blog` — MIT
247. `DraconDev/nextjs-dashboard` — MIT
248. `DraconDev/nextjs-strapi` — MIT
249. `DraconDev/nexus-new-tab` — MIT
250. `DraconDev/nixos-home-save` — MIT
251. `DraconDev/nixpkgs` — MIT
252. `DraconDev/nodejsServer` — MIT
253. `DraconDev/obs-wayland-hotkey` — MIT
254. `DraconDev/one-mil-girls` — MIT
255. `DraconDev/opencode-auto-continue` — MIT
256. `DraconDev/opencode-auto-force-resume` — MIT
257. `DraconDev/opencode-auto-review-completed-todos` — MIT
258. `DraconDev/personal-site` — MIT
259. `DraconDev/pi-auto-review` — MIT
260. `DraconDev/playlist_manager_spotify_API` — MIT
261. `DraconDev/portfolioReact` — MIT
262. `DraconDev/portfolio_flask` — MIT
263. `DraconDev/practice-form` — MIT
264. `DraconDev/practice-git` — MIT
265. `DraconDev/practice-java` — MIT
266. `DraconDev/practice-next` — MIT
267. `DraconDev/practice-prisma` — MIT
268. `DraconDev/practice-python` — MIT
269. `DraconDev/practice-rust` — MIT
270. `DraconDev/practiceStyledComponents` — MIT
271. `DraconDev/practice_100DaysOfCodePython` — MIT
272. `DraconDev/practice_docker` — MIT
273. `DraconDev/practice_go` — MIT
274. `DraconDev/practice_mongodb` — MIT
275. `DraconDev/practice_python` — MIT
276. `DraconDev/preserve` — MIT
277. `DraconDev/privacy-policy` — MIT
278. `DraconDev/protos` — MIT
279. `DraconDev/prove-credit` — MIT
280. `DraconDev/prove-tol` — MIT
281. `DraconDev/pully-canary-secret` — MIT
282. `DraconDev/pully-canary-tcp` — MIT
283. `DraconDev/pully-fleet` — MIT
284. `DraconDev/pully-fleet-control` — MIT
285. `DraconDev/pully-fully-pull-based-fleet-reconciler` — MIT
286. `DraconDev/pully-hello-world` — MIT
287. `DraconDev/quick-draw-screenshot-clipboard` — MIT
288. `DraconDev/r` — MIT
289. `DraconDev/rain_forecast` — MIT
290. `DraconDev/react-practice` — MIT
291. `DraconDev/react-tic-tac-toe` — MIT
292. `DraconDev/react-typescript-lesson` — MIT
293. `DraconDev/receipt-followup-861726` — MIT
294. `DraconDev/receipt-preserve-861726` — MIT
295. `DraconDev/remi-app` — MIT
296. `DraconDev/remote-job` — MIT
297. `DraconDev/remote-work` — MIT
298. `DraconDev/rentagirlfriend` — MIT
299. `DraconDev/repo` — MIT
300. `DraconDev/respec` — MIT
301. `DraconDev/respec-spec-reconciler` — MIT
302. `DraconDev/rust-ai-web-auto` — MIT
303. `DraconDev/rust-dynamic-scraper` — MIT
304. `DraconDev/rust-env-project` — MIT
305. `DraconDev/rust-extensions` — MIT
306. `DraconDev/rust-generalist-scraper` — MIT
307. `DraconDev/rust_course` — MIT
308. `DraconDev/rust_leetcode` — MIT
309. `DraconDev/rustee-rust-templ` — MIT
310. `DraconDev/rustprac` — MIT
311. `DraconDev/s1` — MIT
312. `DraconDev/saas-starter-nextjs` — MIT
313. `DraconDev/sam` — MIT
314. `DraconDev/scrap-me-private-test` — MIT
315. `DraconDev/screensaga` — MIT
316. `DraconDev/search-daemon` — MIT
317. `DraconDev/selenium-basic-examples` — MIT
318. `DraconDev/shared-config` — MIT
319. `DraconDev/sheets_database` — MIT
320. `DraconDev/simple-ai-scrapping-example` — MIT
321. `DraconDev/simple-stripe-example-with-nextjs` — MIT
322. `DraconDev/spec-reconciler` — MIT
323. `DraconDev/sqlite-embedded-continuous-wal-backup-to-object-storage` — MIT
324. `DraconDev/sqlite-ex` — MIT
325. `DraconDev/stripe-guide-nextjs` — MIT
326. `DraconDev/stripe-nextjs-example` — MIT
327. `DraconDev/stripe-payment-with-nextjs` — MIT
328. `DraconDev/stripe-typescript` — MIT
329. `DraconDev/subhub---subcription-tracker` — MIT
330. `DraconDev/subhub-subcription-tracker` — MIT
331. `DraconDev/subtitle_syncer` — MIT
332. `DraconDev/svelte-media-connection-map` — MIT
333. `DraconDev/test-auto-create` — MIT
334. `DraconDev/test-conflict` — MIT
335. `DraconDev/test-github-private` — MIT
336. `DraconDev/test-repo` — MIT
337. `DraconDev/test_banner` — MIT
338. `DraconDev/theme-black-red` — MIT
339. `DraconDev/tiles` — MIT
340. `DraconDev/tinder_auto_swiper` — MIT
341. `DraconDev/todo-addict` — MIT
342. `DraconDev/todo-drizz` — MIT
343. `DraconDev/todolist` — MIT
344. `DraconDev/trpc-prisma-starter` — MIT
345. `DraconDev/typescript-axios` — MIT
346. `DraconDev/typescript-context` — MIT
347. `DraconDev/typescript-lesson` — MIT
348. `DraconDev/typing-games` — MIT
349. `DraconDev/ultratap` — MIT
350. `DraconDev/union-alpha-showcase` — MIT
351. `DraconDev/video-factory` — MIT
352. `DraconDev/video-uploader` — MIT
353. `DraconDev/vidpro-extension` — MIT
354. `DraconDev/vite-react-19-release-example` — MIT
355. `DraconDev/volume-and-video-pro` — MIT
356. `DraconDev/wal-backup` — MIT
357. `DraconDev/wallet-guard` — MIT
358. `DraconDev/warden-goal-probe` — MIT
359. `DraconDev/warden-probe-hook-test` — MIT
360. `DraconDev/warden-showcase` — MIT
361. `DraconDev/warden-vid` — MIT
362. `DraconDev/web-auto` — MIT
363. `DraconDev/web-automator` — MIT
364. `DraconDev/web-games-come-get-me` — MIT
365. `DraconDev/web-games-football-forever` — MIT
366. `DraconDev/web-games-hegemon` — MIT
367. `DraconDev/wezterm-config` — MIT
368. `DraconDev/whatsapp-clone` — MIT
369. `DraconDev/wxt-bun-react-tailwind-sync` — MIT
370. `DraconDev/youtube-clone` — MIT
371. `DraconDev/youtube-music-gen` — MIT
372. `DraconDev/youtube-video-uploader` — MIT
373. `dracon-uk/arcane-action` — MIT

## Every remaining non-MIT repo (profile-wide), accounted

Re-audit scope: 434 DraconDev-owned repos + 7 dracon-uk org repos = 441.
Result: MIT 425, NOASSERTION 8, AGPL-3.0 4, CC0-1.0 1, Apache-2.0 1,
MPL-2.0 1, none 1. Each non-MIT entry:

| Repo | Detected | Disposition |
|---|---|---|
| `DraconDev/Portfolio` | NOASSERTION | Documented skip — custom/third-party license text, not operator AGPL. |
| `DraconDev/adamnagy.github.io` | NOASSERTION | Documented skip — custom text. |
| `DraconDev/arcane` | NOASSERTION | Documented skip — custom text. |
| `DraconDev/azumi-legacy` | NOASSERTION | Documented skip — custom text. |
| `DraconDev/chimera` | NOASSERTION | Documented skip — custom text. |
| `DraconDev/citadel` | NOASSERTION | Documented skip — custom text. |
| `DraconDev/git-arcane-legacy` | NOASSERTION | Documented skip — custom text. |
| `DraconDev/momo` | NOASSERTION | Documented skip — custom text. |
| `DraconDev/awesome-generative-ai` | CC0-1.0 | Documented skip — intentionally CC0. |
| `DraconDev/colly` | Apache-2.0 | Documented skip — intentionally Apache-2.0. |
| `DraconDev/webextensions-examples` | MPL-2.0 | Documented skip — intentionally MPL-2.0 (upstream examples). |
| `DraconDev/saas-starter-turso-bun-version` | AGPL-3.0 | Documented skip — fork; upstream license cannot be relicensed by a fork. |
| `DraconDev/terma` | AGPL-3.0 | Documented skip — archived repo. |
| `DraconDev/bladeandblast` | none | Not in the 373 set. GitHub repo is still empty (no commits pushed); local checkout already carries an MIT LICENSE and its initial commit is queued with the daemon publisher. Detection becomes MIT on first publish. |
| `DraconDev/football-forever` | AGPL-3.0 | MIT committed locally (58838b88) but ahead/behind diverged from remote; pending daemon convergence (merge + push). Not in the 373 set (local mapped repo). |
| `dracon-uk/web-games-deathrun` | AGPL-3.0 | MIT committed locally (ahead 2) but push blocked by the bucket high-water/forward-only pre-push guard (large static images in range); pending the daemon bucket flow. Not in the 373 set (local mapped repo). |

## Fixed in the 2026-12-10 pass (outside the original 373)

Local MIT commits published by explicit push under `dracon-sync maintenance`:
dracon-uk/web-games-polis, dracon-uk/web-games-hellhunter,
dracon-uk/web-games-capture-anime-girls, DraconDev/web-games-neonbreak,
DraconDev/web-games-one-mil-girls, DraconDev/come-get-me, DraconDev/doomtap,
dracon-uk/ai-auto-video, dracon-uk/browser-extensions-shared,
dracon-uk/lfs-probe-20261127, DraconDev/universal-connector (MIT LICENSE
written + committed in the pass). Remote-only DraconDev/bridge-fixture
updated via the Contents API (34.5 KiB AGPL text → MIT).

## dracon-security 0.4.2 gate + package evidence

- `cargo test -p dracon-security --locked` (env RUST_MIN_STACK=33554432,
  DRACON_EPOCH_TEST_HELPER=<fresh debug dracon-sync>): 190 passed, 0 failed,
  6 ignored across 24 suites.
- `cargo build -p dracon-security --release --locked`: ok.
- `cargo clippy -p dracon-security --locked -- -D warnings`: clean.
- `cargo deny check`: advisories/bans/licenses/sources ok.
- Packaged artifact from the publish (`target/package/dracon-security-0.4.2/`):
  LICENSE line 1 is `MIT License`; packaged Cargo.toml `license = "MIT"`.
- Publish order on crates.io: dracon-security 0.4.2 (2026-12-10T00:35Z)
  before dracon-warden 0.113.19 (00:51Z).

## Annotated release tags (dereferenced)

| Tag | Tag object | Commit (`^{}`) |
|---|---|---|
| `dracon-sync-v0.114.2` | 7d7769a90661c4cd25c1475ed75853cc8d2ed9ef | 1baaa819c63d69d6455dd2f0bf320993beebe6be |
| `dracon-system-v0.112.54` | 3d90fe9e246a68ba8a11760f4ffff19c3a4441aa | eed4ba9be1fe0828d3f4c0106a06a05b63a65ed8 |
| `dracon-warden-v0.113.19` | 794f59c7884d59242499bc8ac964402be84fecbc | 24eb0b5a023ebaea270ad3f67cbfcc3b651837ac |
| `dracon-security-v0.4.2` | 4f9107346f24104f95ad48519004379527235388 | 856e46d24f60e4fad6e0f3e5754ff8d5d75cf084 |

All four tags are annotated (`git cat-file -t` → `tag`), pushed to the
github and origin remotes, and deref to the release commits above via
`git ls-remote origin refs/tags/<tag>^{}`. GitHub releases exist and are
non-draft for all four (security release lives in the warden repo,
matching the dracon-security-v0.4.1 pattern).

