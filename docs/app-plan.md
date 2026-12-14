# Zhafir · App plan

> **Prototype reference.** The [current quiz rules](../README.md#quiz-content-and-rewards) supersede the online-only grading and one-time award assumptions below. The Flutter preview grades locally and caps each child's lifetime XP per level. Cloudflare sync remains future work.

**Decision**   Build the Indonesian learning experience first in Flutter for Android and iOS phones and tablets. Use Cloudflare for all backend services. Start with curated, versioned lessons. The CMS, its screens and admin APIs are outside this release.

**First playable goal**   A parent sets up two children. One child learns with oranges offline, reconnects to finish a quiz, receives exactly the XP shown on their map, and opens the next level. The other child can use the same device without sharing progress. The same Flutter player must also run a history lesson without a subject-specific fork.

[Lesson model and API examples](lesson-model.md) · [Figma design audit](figma-readiness.md) · [Terms](../CONTEXT.md)

## Product decisions

| Confirmed | Effect on the app |
|---|---|
| Children 6–12, Bahasa Indonesia, Kelas 1–6 | Short, visible instructions. A playable first lesson with a companion. Age-appropriate scaffolding. |
| Parent account, multiple child profiles | A parent manages access. Grade, buddy, resume point, downloads and awards belong to one child. Parent sign-in method remains open. |
| Each grade gets its own route, lessons can be shared | Subject → optional topic → adventure map. Grade and topic determine progress. One published lesson revision can serve several maps. |
| Option C, guided flexibility | Every level follows **Materi → Latihan → Kuis → reward**. Choose from a supported library and arrange one or more activities inside each stage. |
| Downloaded material and practice offline | Save concrete progress on device. Reconnect to sync, open the quiz and check answers. |
| One configurable XP amount per level | Show the amount before starting. Celebrate practice immediately. Grant XP once on successful online quiz completion. |

The layout, access controls, rollout and failure handling below are recommendations. XP values in the examples are illustrative.

```mermaid
flowchart LR
    Map[Choose unlocked level] --> Pack[Download or resume]
    Pack --> Learn[Materi]
    Learn --> Play[Latihan]
    Play --> Sync{Online?}
    Sync -->|No| Save[Save on device]
    Save -->|Reconnect| Sync
    Sync -->|Yes| Check[Sync progress]
    Check --> Quiz[Kuis]
    Quiz -->|Hint or retry| Quiz
    Quiz -->|All correct| Receipt[Confirm XP once]
    Receipt --> Next[Next stop or rest]
```

## Experience from first launch to return

| Moment | What the person sees or does | Conditions to design |
|---|---|---|
| Adult setup | An adult enters the parent area, authenticates, reviews the data use and permission request, then creates an avatar-based profile. | New or returning family, denied or withdrawn permission, cancellation, expired session and recovery. Keep sign-in UI method-neutral. |
| Handoff | Choose the child. Explain whose turn it is. The child picks a grade if unset and a buddy. Offer a visible way back to the parent. | One or several profiles. Require adult access to manage accounts, change profiles on a shared device or delete data. Preserve an active lesson on cancellation. |
| First play | Choose a subject. Show topics only if needed. Offer one short mission and let the child act early, e.g. “Ketuk keranjang pertama.” | A single available path skips the chooser. Make the first tap count toward the real lesson. No compulsory reading tour. |
| Journey home | A returning child gets **Lanjutkan**, the next useful action, other subjects and downloads. The map shows the next stop and advertised XP. | Locked with a reason, available, downloaded, in progress, ready for quiz, complete, replay, last stop, no published levels and load failure. |
| Materi | A worked example with a picture, short sentence and optional audio. | Multiple cards, long text and missing optional illustration or audio. No hidden requirement to hear a sound. |
| Latihan | Tap groups or compare scenes. Show the effect immediately. Offer a visual hint and let the child finish an action before continuing. | Partial progress, repeated tap, guided completion, reduced motion and an offline checkpoint. Show the explanation after a meaningful attempt. |
| Kuis | Show one question, stable choices and progress such as “Soal 2 dari 3”. Ask the Worker to check it. | Awaiting choice, submitting, wrong, hint, retry, right, assisted success, lost response, restored question. Every question eventually needs a correct response. |
| Reward | The companion celebrates. A server receipt supplies the XP and the next stop. Offer a natural break. | First completion, interrupted award, last stop and replay. Never promise points while the result is unknown. |
| Parent area | Manage profiles, view progress, approve a grade change, control downloads, sound and motion, withdraw permission, sign out or request deletion. | Recheck adult access for sensitive actions. Changing grade retains old progress. Show which local files and pending work will be removed. |

**Example**   Kelas 3 Matematika offers 35 XP for Kebun jeruk. Tapping three baskets of two shows 2, 4, 6. Offline, the child sees “Latihan selesai. Sambungkan internet untuk mulai kuis.” Once online the child applies the idea to four baskets. An incorrect answer gives a hint. Only the last correct answer grants 35 XP. A later replay says “Kamu sudah mendapat 35 XP.” A Kelas 4 review can independently offer 15 XP.

**Second subject**   In IPAS → Sejarah, compare the same village road in two periods. The child taps the changed detail and explains the difference by choosing a statement. Use the same player, help, grading, return and award states. Subject and topic come from the route.

## Flutter and Cloudflare

| Owner | Responsibilities |
|---|---|
| Flutter | Adaptive screens, touch and accessibility, transitions, activity renderers and local practice. A repository coordinates the local store and the API, following [Flutter's offline-first guide](https://docs.flutter.dev/app-architecture/design-patterns/offline-first). |
| [Cloudflare Workers](https://developers.cloudflare.com/workers/) | One HTTPS API. Check family permissions, scope each session to a role and profile, select published content, validate each step, grade privately, unlock levels and return receipts. No client access to database bindings. |
| [Cloudflare D1](https://developers.cloudflare.com/d1/worker-api/d1-database/) | Authoritative families, access decisions, curriculum, versioned activities, attempts, responses, awards and progress. Apply related writes atomically. Start with one database per environment. |
| [Cloudflare R2](https://developers.cloudflare.com/r2/api/workers/workers-api-usage/) | Store immutable, reviewed lesson images and optional narration by content hash. Deliver through a Worker binding. Keep account and quiz data out of media. Bundle essential mascots, UI and fallback art in the app. |

### Frontend boundaries

- Keep navigation and a single stage controller in Flutter. Select a widget by activity type and schema version. A widget accepts validated content and emits a learner action. Lesson data cannot supply executable code, arbitrary URLs, unlock conditions or layout coordinates.
- Get stage lengths, map order, topics, available actions and XP from the API. Derive the progress label from the actual position. A rendering failure offers a supported equivalent activity or a safe exit with progress preserved. Never silently skip a required question.
- Render the map as scrollable stops with a readable list alternative. Focus the current stop after resume. Test 0, 1, 2, 5 and 12 levels. Every stop needs a title, state, action, reward and an accessible description.
- Use [available width and height](https://docs.flutter.dev/ui/adaptive-responsive/best-practices). On phones stack illustration, prompt and actions. In wide layouts keep the scene and answer area side by side. Retain progress when resizing or rotating. Follow the design grid with four columns below 768 logical pixels and eight from 768 upward. Keep the tablet reading area at most 560 logical pixels wide. Reserve safe areas, allow scrolling and keep the primary action reachable.
- Aim for 56 logical pixels on frequent child actions, at least 48 for interactive targets, with space between choices. Test [Flutter's accessibility guidelines](https://docs.flutter.dev/ui/accessibility/ui-design-and-styling), TalkBack, VoiceOver, large text, silent use and [reduced motion](https://api.flutter.dev/flutter/widgets/MediaQuery/disableAnimationsOf.html). Provide a tap equivalent for any drag.
- Keep one guide for prompts and the chosen buddy for encouragement. Connect events to poses with a static fallback. Use one motion at a time, avoid shame on mistakes, and keep the next action available without waiting for animation. Provide visible cues for kids 6–8 and skippable explanation depth for 9–12 within each required stage.

## Downloads and recovery

| Event | Flutter | Worker and D1 |
|---|---|---|
| Download while connected | Request an unlocked level. Save the versioned Materi and Latihan pack, verify its hashes, then mark it available. Handle pause, low storage, retry and removal. | Start or reuse one attempt for that child and level. Pin revision and reward. Exclude quiz keys and drafts. |
| Study offline | Keep the last step, partial interaction state and ordered unsent outcomes. Mark “Tersimpan di perangkat ini.” Keep work per profile, level and attempt. | No round trip for each tap. No award yet. |
| Reconnect | Check the active account and profile. Send pending actions in order with their original IDs. Show “Mulai kuis” only after confirmation. | Validate the pinned step and inputs. Return the server cursor and current question when eligible. |
| Drop during the quiz | Keep the selection on screen. Disable repeated submit while pending. Retry with the same ID. Never mark a connection failure as a wrong answer. | A duplicate returns the saved result. An unseen award appears on home until acknowledged. Acknowledging a receipt cannot grant XP. |
| Another device advances | Fetch current progress. Keep a safe local copy of unsubmitted work until it is reconciled or explicitly discarded. | Reject conflicting cursors. Never credit one action twice or transfer a response to another revision. |
| New content appears | Complete the pinned run. A future start can fetch the new release. A revoked or incompatible pack shows a recoverable message. | Keep the original keys and media available for active attempts. Withhold withdrawn material at next contact. |
| Account or profile changes | Immediately hide the previous child's content, queue and progress. On logout or confirmed deletion clear local access and private files. Warn before discarding pending progress. | Revoke affected sessions. Check ownership and current permission before each sync. A device offline cannot receive immediate remote revocation. |

Downloads require a prior authorized online start. Use a bounded offline access period and revalidate before new downloads. Deleting a media download preserves saved actions. If required media fails integrity checks, offer retry or another downloaded level. A decorative image may fall back to the bundled static asset.

## Parent access and launch checks

- Keep parent authentication open. Plan for a revocable parent session and a child session restricted to a single profile. A child session cannot read sibling progress, manage the account or grant permission. Store tokens in platform-protected storage and rotate or revoke them on access changes. See [OWASP session management](https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html) and [mobile storage guidance](https://mas.owasp.org/MASVS/controls/MASVS-STORAGE-1/).
- Separate adult authentication, permission for processing child data, and the in-app parental gate. Record permission version, scope, time and withdrawal. Avoid a child's real name, school, precise location, photo, microphone, advertising IDs and public rankings. Use an avatar. Keep answers and identifiers out of diagnostics. Decide retention and deletion for profile data, attempts, downloads and backups before launch.
- Review [UU 27/2022, article 25](https://peraturan.go.id/files/Salinan+UU+Nomor+27+Tahun+2022.pdf#page=13), [PP 17/2025, article 21](https://www.peraturan.go.id/files/pp-no-17-tahun-2025.pdf#page=13) and [Permen Komdigi 9/2026](https://peraturan.bpk.go.id/Details/346040/permenkomdigi-no-9-tahun-2026) with Indonesian counsel. Verify age assurance, parental permission, child-specific design and the risk assessment for under-13 access. A parent-owned account alone does not establish compliance.
- Check [Apple's app rules](https://developer.apple.com/app-store/review/guidelines/), [Google Play Families](https://support.google.com/googleplay/android-developer/answer/9893335?hl=en) and [Google's account deletion requirements](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en). Include parent-controlled deletion in the app and a web request path on Workers. Keep external links in the parent area.
- Confirm production data handling before provisioning. An [Asia-Pacific D1 location hint](https://developers.cloudflare.com/d1/configuration/data-location/) does not guarantee storage in Indonesia. Separate staging and production, limit credentials to Workers, test [D1 recovery](https://developers.cloudflare.com/d1/reference/time-travel/), and ensure a restore respects withdrawals and deletions. Measure query latency, failed downloads, sync conflicts and storage against [D1 limits](https://developers.cloudflare.com/d1/platform/limits/) with synthetic traffic.

## Delivery order and verification

1. **Before implementation**   Choose parent sign-in and recovery. Resolve the highest-priority [design gaps](figma-readiness.md). Confirm profile switching, offline expiry and privacy requirements. Test the first tap, retry, reconnect and exit with younger and older children under appropriate supervision.
2. **One complete journey**   Use two profiles and Kelas 3 Matematika. Show a pinned download, offline practice, a wrong answer, assisted success, exactly one award and the next stop. Verify retries during a lost final response, app restart, and switching siblings.
3. **Prove configurability**   Share the lesson with Kelas 4 at another position and reward. Change only Kelas 3 during a run. Test a revision with two material cards, two practice activities and three questions. Add IPAS → Sejarah. No map, stage or XP constant should require a Flutter edit.
4. **Test on devices**   Check narrow phones and tablets in portrait, landscape and split view on Android and iOS. Include large text, muted sound, assistive technology, airplane mode, low storage, repetitive taps, app backgrounding and two-device conflicts.
5. **Expand content deliberately**   Import reviewed paths across all six grades, test assets against actual prompts and counts, verify private keys never ship, and rehearse content rollback. Add the CMS only after the app contract works across subjects.
