# Marketing Agent

A local-first marketing assistant that **plans, writes, designs, schedules and publishes** social posts for any
number of brands. A local LLM (Ollama) writes each week's posts, a localhost dashboard lets you edit and approve
them, the agent renders on-brand images and 9:16 video reels from HTML templates, and a background runner
publishes them on schedule, either through the official APIs (Facebook, Instagram, LinkedIn) or through a real,
visible Chrome window driven by Playwright.

Everything runs on your own PC with no paid services. Nothing is posted without your approval.

<p align="center">
  <img src="docs/tip-card-light.png" width="30%" alt="Generated tip card, light theme">
  <img src="docs/tip-card-dark.png" width="30%" alt="Generated tip card, dark theme">
  <img src="docs/offer-card-dark.png" width="30%" alt="Generated offer card">
</p>
<p align="center"><sub>Visuals rendered by the agent for the bundled fictional demo brand, <code>brands/example</code>.</sub></p>

## Highlights

- **Brand profiles as data**: audience, tone, do/don't lists, offers, cadence, content mix and visual themes live
  in `brands/<slug>/profile.yaml`. Adding a brand needs no code.
- **LLM planning with structured output**: a week of posts with a content mix (tips, use cases, offers, questions,
  showcases) and rotating angles, each rewritten per channel.
- **Generated visuals**: Jinja HTML templates are rendered to PNG and to MP4 reels (frame by frame with ffmpeg),
  in light and dark variants for A/B comparison, with generated or royalty-free background music normalised to
  about -15 LUFS.
- **Safe publishing**: approval workflow, posting windows, per-channel daily limits, minimum spacing, dry runs,
  failure screenshots and desktop notifications. An interrupted post is never retried automatically.
- **Pluggable publishers**: Playwright browser publisher plus Graph API (Facebook, Instagram Reels) and LinkedIn
  API publishers, tested against mocked HTTP transports.

## Tech stack

Python 3.11+ · FastAPI · Jinja2 · HTMX · SQLite · Ollama · Playwright · ffmpeg · httpx · unittest

## Setup (once)

1. Run **`setup.bat`**. It creates `.venv`, installs the requirements, creates the database and pulls the
   Ollama model named in `config.yaml` if it is missing. It uses your installed Google Chrome, so there is
   no browser download.
2. In `brands/example/profile.yaml`, set `channels → facebook_page → page_url` to your Page's address
   (e.g. `https://www.facebook.com/YourPage`). Check that `page_name` matches the Page name exactly. The
   publisher refuses to post if the composer isn't posting as that name.
3. Run **`login_facebook.bat`**. A separate Chrome profile opens (`data/chrome-profile`, used only by
   this app). Log in to Facebook, open your Page, click **Switch** if Facebook offers it, then close the window.
   Facebook can be in English or Bulgarian (other languages: add `labels:` to the channel in the profile).
4. Run **`start_agent.bat`**. It opens the dashboard at http://127.0.0.1:8765. The runner starts with it.
5. Optional: **`install_autostart.bat`** registers a Task Scheduler task that starts the agent (no console
   window) 30 s after you log in to Windows. Remove it with `uninstall_autostart.bat`.

## Weekly use

To stop queued publishing, double-click **`stop_agent.bat`** or click **Stop runner** in the
dashboard header. Any publish already underway finishes; the dashboard stays open and queued posts
are preserved. The indicator may show **Runner stopping** until that publish finishes; refresh to
see **Runner off**. To resume, close the application and launch `start_agent.bat` again.
The stop applies to the current application session, including when started by Task Scheduler;
it does not disable autostart at the next login.

1. Dashboard → **Generate a week of posts**: it writes 5 drafts with the mix and windows from the profile
   (about 1–2 minutes on a mid-range GPU).
2. Open each draft. Edit the text, time, hashtags or link, and add or upload an image. **Dry run** opens Chrome,
   fills in the post and saves a screenshot without clicking Post.
3. **Approve**. A post with a time becomes `scheduled`. Nothing posts without approval unless you set
   `auto_approve: true` on that brand's channel.
4. The runner checks the queue every 3 minutes and posts what is due, one post at a time, at a human pace.
   **Post now** queues an approved post right away.

Statuses: `draft → approved → scheduled → posting → posted / failed` (and `rejected`).

## What happens when things go wrong

- **Any publisher error:** a screenshot goes to `data/screenshots/`, the post is marked `failed` with the
  reason, and you get a Windows notification plus an entry under **Alerts** in the dashboard. Fix it, set a new time
  if needed, then **Save & approve**.
- **PC was off:** on the next start, due posts still go out if their window (from the profile) hasn't ended.
  Otherwise they are marked failed with "Missed its posting window".
- **App closed mid-post:** the post is marked failed ("Interrupted") and is *not* retried automatically,
  because that could post it twice. Check the Page, then **Mark as posted** or reschedule it.
- **Facebook checkpoint, captcha or logout:** the post fails. Resolve it by hand with `login_facebook.bat` (stop
  the agent first, because the Chrome profile can only be open once).
- Safety limits in `config.yaml`: at most 3 posts per channel per 24 h, and at least 30 min between posts.

## Brands

Each brand is a folder: `brands/<slug>/profile.yaml` plus `assets/`. **To add a brand, copy
`brands/example` to a new folder and edit it. No code changes are needed.** The profile holds what the brand is, its audience,
offers, tone, do/don't lists, links, hashtags, channels, cadence (posts per week, days, time windows),
content mix (tip / showcase / offer / question), images and sample posts in the brand voice.

**Showcases of real businesses:** an asset with `kind: showcase` is only used, or allowed on approval,
when `owner_agreed: true` (the owner agreed to be shown and named) or `anonymized: true` (you blurred it).
Without them, showcase posts use
your own promo image and the writer is told not to claim a specific client project.

## Visuals: images, videos and screenshots

Every planned post gets a visual made locally from HTML templates in the brand's own fonts,
colours and logo (`visuals:` in the profile). The writer also produces the text printed on the image.

| Template | Output | Used for |
|---|---|---|
| `tip_card` | image | headline and 3 numbered checks |
| `tip_reel` | MP4 9:16, about 10 s | the same, animated, with an end card |
| `question_card` | image | engagement questions |
| `offer_card` | image | prices from `visuals.offer_plans` |
| `screenshot_card` | image | live screenshot of the tool, desktop and phone |
| `before_after` | image | split before/after of a showcase |
| `phone_pair` | image | before/after on two phones |
| `before_after_reel` | MP4 9:16, about 21 s | hook, Before (desktop + phone, problems), one orange wipe, After (improvements), How it works, end card |

- `visuals.by_kind` sets which templates each post kind rotates through.
- **Sound:** every video gets background music (`visuals.audio`): a track from `brands/<slug>/music/` (your own
  royalty-free tracks, rotated), otherwise a calm bed generated on the PC, normalised to about -15 LUFS.
  Timed sound effects exist but are off (`effects: false`).
- **Light and dark versions:** every visual is rendered in each theme. The post page shows them side by side;
  **Use paper / Use night** switches which one is posted (uploads and screenshots stay attached).
- **Colour themes:** `visuals.themes` defines `paper` (the website's look) and `night` (the dark promo-video
  look with the orange glow). New posts alternate through `theme_rotation`, and each post records its theme
  (shown on cards, the post page and History), so the metrics can later compare them as an A/B test. Put one
  name in `theme_rotation` to stop rotating. In headlines, `*words*` are highlighted in the accent colour.
- On a post's page in the dashboard you can change the template or the image text and click **Render visual**,
  or **Take a screenshot** of any page (desktop or phone) and attach it.
- The before/after reel follows the brand's own reels: hook, "Before" (desktop + phone, the showcase's `issues`),
  one orange wipe to "After" (its `wins`), "How it works" (`visuals.steps`), end card. Nothing scrolls.
- Showcases come from `showcases:` in the profile and are used only when `owner_agreed: true`, or when
  `anonymized: true`, in which case the screenshots are blurred and the name is never mentioned.
- Videos are 9:16 reels (`visuals.reel_size`; Facebook posts every video as a reel), with content kept clear of
  the areas Facebook covers and a first frame that works as the cover. They are rendered frame by frame and encoded with ffmpeg. Images take about
  1 s and videos about 15 s. Rendered files go to `data/media/`.
- Command line: `python -m agent visuals --brand example` adds visuals to queued posts that have none;
  `--post 14 --template before_after_reel` re-does one post; `--keep-text` adds the missing light/dark version to queued posts
  without rewriting their text; `python -m agent screenshot <url> --device phone`.

Links get UTM tags automatically (`utm_source=facebook&utm_medium=social&utm_campaign=<brand>-<week>`).

## Settings (`config.yaml`)

- `llm.model`: any Ollama model (`gemma4:12b` by default; `qwen3:14b` also works).
- `browser.dry_run: true`: the whole system runs normally but never clicks Post (good for a first week).
- `runner.*`: check interval and safety limits. `dashboard.port`: the dashboard port.

## Command line

```
.venv\Scripts\python -m agent plan --brand example [--start 2026-11-23]
.venv\Scripts\python -m agent list
.venv\Scripts\python -m agent tick        # run one runner check now
.venv\Scripts\python -m agent stop        # stop the dashboard's runner
.venv\Scripts\python -m agent serve [--no-runner]
```

## Layout

```
agent/
  planner.py        week plan: slots, content mix, topics, per-channel copy (Ollama)
  llm.py            Ollama client (structured JSON output)
  db.py             SQLite queue (data/agent.db)
  runner.py         background loop: due posts, windows, limits, failure handling
  notify.py         Windows toast + dashboard alerts
  publishers/       one module per channel; facebook_browser.py = Playwright + Chrome
  dashboard/        FastAPI + Jinja + HTMX
brands/<slug>/      profile.yaml + assets/
data/               database, logs, screenshots, uploads, Chrome profile (never commit)
```

Logins live only in `data/chrome-profile`. No secrets are stored in code or config.

## Rules built in

- Posting only: no likes, follows, DMs or comments.
- A real, visible Chrome at a normal pace with slight timing variation. No stealth, fingerprint spoofing or captcha
  bypass.

## Next milestones

- Native Facebook scheduling through the Graph API, so posts go out while the PC is off: add `publishers/facebook_graph.py`.
- Metrics: likes, comments, shares and clicks per post into the `metrics` table, with a summary fed into next week's plan.
- More channels (Instagram, LinkedIn, X, Reddit): a new publisher module plus a `CHANNEL_STYLE` entry in `planner.py`.
- Optional AI-generated photos (local SDXL/Flux via ComfyUI) as another template source.

## Publishing through the official APIs (LinkedIn, Facebook, Instagram)

Three publishers post through each service's own API instead of a browser window. They work while Chrome is
closed, they are allowed by the services' terms, and every step is written to the post's log. Approval works exactly as before: nothing goes out that you did not approve.

| Publisher | Posts | Limits |
|---|---|---|
| `linkedin_api` | text, one picture, or one video | video 3 s to 30 min, MP4 |
| `facebook_api` | text with link, one picture, or a video | upright videos of 3-90 s go out as Reels |
| `instagram_api` | Reels only | Instagram's API takes pictures only from a public web address |

Setup (once per service):

1. Copy `.env.example` to `.env` and paste the tokens there. Tokens are never put in a profile or in code.
2. **LinkedIn:** create an app at linkedin.com/developers and attach it to your Company Page. Posting as the page
   needs the `w_organization_social` permission, which LinkedIn grants after reviewing the app; posting as yourself
   needs `w_member_social`. In the profile set `channels.linkedin.author` to `urn:li:organization:<page id>` (the
   number in the page's admin URL) or `urn:li:person:<id>`, then `enabled: true`. LinkedIn tokens expire after about
   two months; a failed post will say when the token needs renewing.
3. **Facebook:** create an app at developers.facebook.com, get a long-lived Page access token with
   `pages_manage_posts`, `pages_read_engagement` and `pages_show_list`, and put it in `META_PAGE_TOKEN`. In the
   profile set `channels.facebook_page.publisher: facebook_api` and `page_id`. To go back to the browser, set
   `publisher: facebook_browser` again.
4. **Instagram:** make the account a business account, link it to the Facebook Page, add `instagram_basic` and
   `instagram_content_publish` to the same token, and set `channels.instagram.ig_user_id`, then `enabled: true`.
5. Open a post in the dashboard and press **Dry run**. For Facebook and Instagram it checks the token against the
   service without posting; for LinkedIn it checks the profile and the text only (a posting-only token cannot be
   read back).

Each enabled channel gets its own version of every planned post, written for that channel.

Not yet proven against the real services: these publishers were written from the documentation (LinkedIn 202611,
Graph API v27.0) and tested with faked responses. Expect to adjust details on the first real posts. Meta may also
require the app to be in Live mode, or reviewed, before posts are visible to everyone; check that first.

## Running the tests

```
.venv\Scripts\python -m unittest discover -s tests
```

---

© xxafthxx. All rights reserved. The source is published for portfolio purposes.
