# Lessons, maps, and progress in D1

> **Prototype reference.** The [current quiz rules](../README.md#quiz-content-and-rewards) supersede the online-only grading and one-time award assumptions below. The Flutter preview grades locally and caps each child's lifetime XP per level. Cloudflare sync remains future work.

The [app plan](app-plan.md) describes the experience. This is the proposed data contract for Flutter and Cloudflare Workers. The content source for the first release is a reviewed private import of the [curriculum sample](samples/kurikulum-sd.json). A future editor can produce the same records. The full file includes answers and draft content. Keep it out of Flutter builds, downloadable packs, and public buckets.

## One example across two grades

In **Kebun jeruk**, a child taps three baskets of two oranges, sees **2 → 4 → 6**, then connects those taps to **2 + 2 + 2 = 6**. The quiz changes to four baskets. The same published lesson can appear as a review in another grade. These are illustrative placements.

| Map | Level ID | Position | Initially | After a Kelas 3 update |
|---|---|---:|---|---|
| Kelas 3 · Matematika | `m3-groups` | 4 | Kebun jeruk v1 | Pesta jeruk v2 |
| Kelas 4 · Matematika | `m4-review` | 1 | Kebun jeruk v1 | Kebun jeruk v1 |

A run already in progress stays on v1. A Kelas 3 download started after the change gets v2. Reordering preserves completion. A different learning goal gets a different level ID. Changing grades preserves progress in the old grade, with separate completions for each map.

## Keep the curriculum traceable

Store the subject, phase, element, edition and source for each **Capaian Pembelajaran** (CP). An educator turns a CP into specific **Tujuan Pembelajaran** (TP) and orders those objectives across a phase in an **Alur Tujuan Pembelajaran** (ATP). Keep the reviewed objective sequence distinct from the game map, which can add practice and reviews. See [Kemendikdasmen's TP and ATP guidance](https://pusatinformasi.rumahpendidikan.kemendikdasmen.go.id/hc/id/articles/52513306767897-Perumusan-Tujuan-Pembelajaran-TP-dan-Penyusunan-Alur-Tujuan-Pembelajaran-ATP).

The sample cites [046/H/KR/2025, Lampiran II](https://kurikulum.kemendikdasmen.go.id/file/1753929861_manage_file.pdf). The [June 2026 clarification](https://www.kemendikdasmen.go.id/siaran-pers/15636-capaian-pembelajaran-baru-telah-terbit-yang-berubah-hanya-mata-pelajaran-agama-dan-budi-pekerti) limits that amendment to Agama dan Budi Pekerti. Before release, an educator should verify each TP, grade placement, example and answer against the applicable edition. A sample path's broad `tujuan` can cover several level objectives.

| Sample | Coverage in this dataset |
|---|---|
| Fase A · Kelas 1–2 | Matematika, Bahasa Indonesia, Pendidikan Pancasila |
| Fase B · Kelas 3–4 and Fase C · Kelas 5–6 | The same three subjects plus IPAS. Alam and Sejarah open independent paths inside IPAS. |
| Source → mapped routes | 13 phase/topic templates expand into 22 grade–subject routes and 26 grade–topic paths. Two levels per sample path yield 52 placements sharing 26 published lessons. |
| Revisions | 26 published and 26 alternate examples. All 52 quiz item IDs recur in the alternate content with a different prompt and correct choice. Never grade by the source question ID alone. |

## Tables and constraints

Use foreign keys and unique indexes for identity and order. Store variable activity data as [D1 JSON in TEXT columns](https://developers.cloudflare.com/d1/sql-api/query-json/) with `CHECK(json_valid(...))`. Validate the actual shape and allowed values in the importer and Worker. Large media lives outside D1.

| Table | Main fields | Rule |
|---|---|---|
| `accounts`, `profiles` | `accounts(id, status)`, `profiles(id, account_id, avatar_id, grade, buddy_id, status)` | An adult manages multiple profiles. No child credentials. Grade 1–6 and buddy can be unset while onboarding. |
| `permissions`, `sessions` | Account, profile, notice version and decision time for permission. Account, optional profile, scope, token digest, expiry and revocation for sessions. | Separate adult and single-child access. Record withdrawal. Adult authentication method remains open. |
| `subjects`, `outcomes` | Subject ID and name. Outcome ID, subject, phase, element, source URL, edition and reference. | Retain each edition used. |
| `objectives` | `id, outcome_id, description, sequence_ref, sequence_position` | Order within the reviewed ATP, when supplied. |
| `routes`, `paths` | `routes(id, grade, subject_id)`, `paths(id, route_id, topic_key, title)` | Unique grade and subject pair. One path per topic. Use a non-null default key for subjects without a chooser. |
| `lessons`, `lesson_revisions` | `lessons(id, objective_id)`, `lesson_revisions(id, lesson_id, version, title, state, published_at)` | One primary TP per lesson initially. Unique version per lesson. Published content is immutable. |
| `revision_assets` | `revision_id, asset_id, content_hash, media_type, byte_length, required` | Manifest for each pinned pack. Resolve a logical asset ID to a versioned R2 object or a bundled fallback. |
| `levels` | `id, path_id, position, published_revision_id, reward_xp` | Unique position per path. The placement sets the reward and pins a published revision. |
| `activities` | `id, revision_id, stage, position, type, schema_version, config_json` | Unique position per revision and stage. Each quiz question gets a row. Fresh activity IDs per revision. |
| `activity_keys` | `activity_id, grading_rule_json, hint, explanation` | Grading rules stay private. Release only the hint or explanation appropriate to the current step. |
| `attempts` | `id, profile_id, level_id, revision_id, reward_snapshot, current_activity_id, cursor, status` | One open attempt per profile and level, enforced by a partial unique index. Snapshot the reward and revision together. |
| `responses` | `attempt_id, activity_id, submission_id, expected_cursor, request_hash, write_token, action, answer_json, result_json, created_at` | Unique attempt and submission pair, and unique accepted cursor per attempt. Store retries, hints and outcomes as separate actions. |
| `level_progress` | `profile_id, level_id, completed_at, last_played_at` | One row per profile and placement. Resuming a replay preserves the first completion. |
| `awards` | `id, profile_id, level_id, amount, attempt_id, awarded_at, seen_at` | Unique profile and level. Sum granted amounts for earned XP. The ID doubles as a receipt. |

Use a linear order within each path initially. A level opens when its predecessor is complete. Preserve prior completions and open attempts when moving a stop. A new level cannot silently become a prerequisite for a run already underway. The Worker derives availability for the active grade. A new IPAS topic starts its own path.

## What can vary

Every revision has **one or more activities in each stage**. An author can choose, order and vary the length within each stage. The Flutter player always follows **Materi → Latihan → Kuis → reward**. A reward is the result of progression, outside the content supplied by the lesson.

| Stage and order | Activity ID | Type | What appears |
|---|---|---|---|
| Materi 1 | `groups-v1-intro` | `story` | A basket with two oranges and a short introduction. |
| Latihan 1 | `groups-v1-practice` | `equal_groups` | Tap each of three baskets and see the total. |
| Kuis 1 | `groups-v1-q1` | `single_choice` | Four baskets of two. Choose 6 or 8 oranges. |
| Kuis 2 | `groups-v1-q2` | `single_choice` | Select the repeated addition for 3 × 4. |

The two quiz activities have private keys. The first accepts `opt-72`. The practice is a guided demonstration with a verifiable end state. A revision with an extra practice step still works with the same Flutter screens. A new game mechanic requires shipping a renderer before publishing content that uses it.

| Supported type | Configuration | Completion or evidence |
|---|---|---|
| `story` · Materi | Short blocks, optional illustration, accessible description and optional narration | Child continues after the example. |
| `equal_groups` · Latihan | Group count, items per group, container and object IDs | Each distinct basket counted once. Derive totals and equation from the same numbers. |
| `compare_scenes` · Latihan | Before and after scene IDs, labels, focus detail | Reveal both scenes and identify the change using a tap. |
| `single_choice` · Latihan or Kuis | Prompt, options with stable IDs and optional per-option art | Practice can include local coaching. Quiz answers are checked by the Worker. |

Start with these four types. For division, fractions and earth motion, support a reviewed illustrated explanation plus an active practice choice until a matching interactive model is ready. Never infer the operation from an art ID. `Pesta jeruk` and `Berbagi rata` both use `Bagi`, for multiplication and division respectively.

### One configurable award

Set a positive whole number of XP on each placement. For example, Kelas 3 could offer 35 XP for `m3-groups` while the Kelas 4 review offers 15 XP. Snapshot the advertised amount at online start or download. Completing all quiz questions correctly, with retries allowed, earns that amount once. A completed level shows its actual award on any replay. No XP for individual actions, practice sync or replay. Ignore the sample's legacy `xpMateri` and `xpJawabanBenar` when importing. Assign and review an explicit amount for each level.

### Import checks before activating a placement

1. Expand each sample grade. Match subject, phase, topic, and approved objective. Reject missing prerequisites, cycles, and duplicate positions. Preserve source IDs only for traceability.
2. Convert each `terbit` into a draft revision to review. Keep `alternatif` separate. Current `latihan` has a question and explanation only. Supply an explicit interaction, success condition and coaching. Never auto-generate a key from prose.
3. Validate stage order, supported type/version, numbers, choice IDs, private keys, hints, text, accessibility labels and media. Check that the art can represent the specified values. A four-piece cake cannot illustrate a story about two halves.
4. Upload versioned assets first. Then insert the complete validated revision and switch only the selected placements in a single D1 batch. Retain old revisions and their assets for pinned attempts. Roll back by repointing future starts. Withdraw unsafe content explicitly and preserve previously earned XP.

## What Flutter exchanges with the Worker

All child requests carry a session scoped to one profile. The Worker checks that scope on every access and derives the learner from the session. Child-specific responses are private and excluded from shared caches.

| Request | Result |
|---|---|
| `GET /v1/me/home` | Current grade, buddy, subject choices, last active run, earned XP and any pending return to a reward. |
| `GET /v1/me/paths/{pathId}` | Ordered levels with titles, availability, progress and offered rewards. Open attempts show their pinned amounts. Completed levels show historical amounts. |
| `POST /v1/me/levels/{levelId}/attempts` | Start or resume a pinned run online. Repeating a start returns the open run. Request replay explicitly for a completed level. |
| `GET /v1/me/attempts/{id}/pack` | Download Materi and Latihan activities, coaching, media manifest with hashes and quiz count. Exclude quiz questions, keys and unpublished content. |
| `POST /v1/me/attempts/{id}/responses` | Submit one material acknowledgement, practice outcome, hint request or quiz choice. Save one response per action. |
| `GET /v1/me/attempts/{id}` | Authoritative stage, cursor, latest feedback, pending or completed reward and next action. Only expose the current quiz question after all practice steps have synced. |
| `PUT /v1/me/awards/{id}/seen` | After the child sees the reward, acknowledge it for this profile. Repeated acknowledgements are harmless. Only the original completion can create the award. |

### Example pack activity

```json
{
  "attemptId": "run-91",
  "levelId": "m3-groups",
  "revisionId": "groups-v1",
  "title": "Kebun jeruk",
  "stageCounts": { "learn": 1, "practice": 1, "quiz": 2 },
  "activity": {
    "id": "groups-v1-practice",
    "stage": "practice",
    "position": 1,
    "type": "equal_groups",
    "schemaVersion": 1,
    "config": {
      "prompt": "Ketuk tiap keranjang. Berapa jumlah jeruknya?",
      "groupCount": 3,
      "itemsPerGroup": 2,
      "containerAssetId": "basket-empty",
      "itemAssetId": "orange"
    }
  }
}
```

The empty basket is a proposed export. For now, the [basket SVG](../assets/subjects/keranjang.svg) already contains two oranges. Use that filled basket only for groups of two and never add extra fruit over it. For flexible counts, compose the empty container and [individual orange](../assets/subjects/jeruk.svg). Check the visual, accessible description and result against the numbers in one test.

### Online quiz exchange

After syncing, the app receives the next question. Display order never determines the answer.

```json
{
  "attemptId": "run-91",
  "cursor": 2,
  "activity": {
    "id": "groups-v1-q1",
    "stage": "quiz",
    "position": 1,
    "type": "single_choice",
    "schemaVersion": 1,
    "config": {
      "prompt": "Ada 4 keranjang. Tiap keranjang berisi 2 jeruk. Berapa jumlahnya?",
      "options": [
        { "id": "opt-31", "text": "6 jeruk" },
        { "id": "opt-72", "text": "8 jeruk" }
      ]
    }
  }
}
```

The child chooses six. Flutter persists the request before sending it.

```json
{
  "submissionId": "try-003",
  "expectedCursor": 2,
  "activityId": "groups-v1-q1",
  "action": "answer",
  "answer": { "optionId": "opt-31" }
}
```

The Worker returns coaching. The question stays open. The cursor increments for every accepted action, including a wrong answer or hint.

```json
{
  "submissionId": "try-003",
  "cursor": 3,
  "result": "retry",
  "feedback": "Tambahkan 2 sebanyak empat kali.",
  "xpDelta": 0,
  "nextActivityId": "groups-v1-q1"
}
```

Selecting `opt-72` on a new try advances to the second question. The final correct answer returns the completion, actual award, updated XP and the next available stop or end of path. Store first-try success and use of help separately from eventual completion.

### If the final answer succeeds but the app closes

The child had 40 XP and finishes a 35 XP level. The Worker commits the award, but the response never reaches Flutter. On relaunch, the home request returns the unseen award. Resending the original last answer returns that same receipt.

```json
{
  "submissionId": "try-005",
  "cursor": 5,
  "result": "completed",
  "levelId": "m3-groups",
  "awardId": "award-19",
  "xpDelta": 35,
  "totalXp": 75,
  "nextLevelId": "m3-sharing"
}
```

Flutter displays the award once per receipt ID, acknowledges it after display and refreshes the profile total. A later replay returns zero new XP. If the reward for future attempts changes to 45 XP, the earned amount stays 35. A lost acknowledgement can show the receipt again on another device, but it cannot add points.

## Consistency under retries and edits

1. Authenticate, check profile ownership and permission, then look up `(attempt_id, submission_id)`. Return the exact saved response for the same request even after advancement. Reuse with different content is a conflict.
2. Check active status, cursor, revision membership, current activity and allowed action. Validate submitted IDs and values against the pinned config. Grade with private keys. Validate practice completion against the mechanic, never a client-supplied XP amount.
3. Use [bound statements](https://developers.cloudflare.com/d1/worker-api/prepared-statements/) in one [transactional D1 batch](https://developers.cloudflare.com/d1/worker-api/d1-database/). Insert the accepted action only while the expected cursor and access are valid. Gate every mutation on that newly accepted action using a unique server-generated write token. A conditional update affecting zero rows does not itself roll back a batch. Guard the cursor, award, completion, and stored response together.
4. Compute the saved XP delta from the award actually inserted for this action. A unique award constraint protects replays across revisions. Return a receipt only after commit. If another device won the race, refetch the receipt or report a stale cursor and resume the authoritative state. Never reapply a stale action to a different question.
5. In Flutter, resend the same ID and body after connection loss. Store a receipt once and display the server total. Keep the cursor monotonic if an older receipt arrives late. Compare an interrupted offline queue with the server before replaying any unsynced steps.
