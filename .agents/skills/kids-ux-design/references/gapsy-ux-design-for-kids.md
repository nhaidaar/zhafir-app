# Gapsy Studio’s UX Design for Kids

Ilya Markin’s guide ties engagement and caregiver trust to children’s changing reading, motor, and social abilities. Children can reject experiences aimed at even a nearby age. Treat age bands and sizes as design starting points. [Original article](https://gapsystudio.com/blog/ux-design-for-kids/)

## Development and interaction

| Age | Design implications |
| --- | --- |
| 3–5 | Short attention and limited dexterity favor exploratory play with visible consequences. Use a character to demonstrate and narrate one action at a time. |
| 6–8 | Emerging readers start to value rules, fairness, and completion. Introduce mechanics through practice and show milestones with a progress bar or badge shelf. |
| 9–12 | Familiar controls and mature styling respect growing peer awareness. Support identity through themes or avatars. If social interaction is in scope, consider preset messages or moderation. |

### Grip, hit areas, and gestures

Young children may land several fingers at once or rest their thumbs on the screen. Increase hit areas and gaps together and reserve grip zones, especially the lower corners, for low-consequence touches. Use single taps and page-like swipes in early flows. Avoid double-tap, pinch, multi-finger gestures, and long-press menus for core play. Try demonstrating a gesture in about a second as a quick way to judge its complexity.

![Four panels show lower-corner grip zones, a larger button, tap and swipe gestures, and sound paired with a button press.](images/touch-and-gestures.jpg)

Look at the tablet diagram while placing exits and primary controls. Trace where children’s thumbs land during a two-handed grip, then measure the actual tappable area and the gap to the next control. Keep the press response visible even when the resulting action takes longer. [Original figure](https://gapsystudio.com/storage/editor/new-article-ux-for-kids-02.jpg)

### Pre-reader cues and feedback

Use familiar objects for abstract actions. A house signals Home, a chest suggests storing work, a map represents activities, and a caregiver icon offers adult help. Acknowledge the press immediately because a silent delay invites repeated taps. Use spoken prompts for instructions, confirmations, and recovery, with a quiet reminder after inactivity. Show where a correct piece lands. Return an incorrect piece gently so the child can try again.

![A text-heavy control is paired with a child-facing example that uses larger pictograms and spoken guidance.](images/pre-reader-interface.jpg)

Pair a spoken instruction with a visible cue that points to its object. For example, highlight the basket while the narrator asks the child to put a card there. Test what the child thinks the icon does before tapping, then test whether the resulting change makes sense with sound muted. [Original figure](https://gapsystudio.com/storage/editor/new-article-ux-for-kids-03.jpg)

## Case studies

### CreatorSet

For its roughly 9–14 audience, the marketplace paired instant effect previews and visual search tags with a high-contrast dark interface and fewer shopping steps. On touchscreens, give previews a direct tap affordance.

### Toca Boca

Responsive objects and reversible play make a virtual kitchen work without scores, timers, or text tutorials. Try a resettable sandbox when exploration is the purpose of the activity.

![The Toca Boca example shows an illustrated room with characters on display, a preview screen, and a play button within the scene.](images/toca-boca-example.jpg)

The figure shows how the scene itself can offer things to explore. In a learning activity, let children discover what a pictured object does by touching it and seeing an immediate, reversible change. [Original figure](https://gapsystudio.com/storage/editor/new-article-ux-for-kids-04.jpg)

### Duolingo Kids

Letter tracing, immediate celebration, and pacing that adjusts to mistakes make repetition manageable. Tie feedback to the skill being practiced.

![Five Duolingo Kids screens show letter tracing, a story, picture choices, a lesson path, and a letter-to-picture activity.](images/duolingo-kids-example.jpg)

The screens illustrate ways to vary practice while keeping each task short. Give the child a clear action inside the lesson and show progress between lessons. If the child repeatedly misses an answer, offer a simpler practice item before adding another rule. [Original figure](https://gapsystudio.com/storage/editor/new-article-ux-for-kids-05.jpg)

### Sesame Street

A familiar character talks the child through actions and outcomes. Write the mascot’s lines around what the child can do next. [Video embedded in the article](https://www.youtube.com/watch?v=Vo2lifGSAJA)

## Worked example for the learning app

For a preschool tablet activity about sorting picture cards, put the cards and baskets inside comfortable reach and away from the grip corners.

1. Demonstrate one placement with motion and a brief spoken prompt. Give the child the same setup to try, with a replay control if they need to see it again.
2. Make a card highlight as soon as it is selected. Let the child drag it into a basket or tap the card and then the basket. Check that two quick taps cannot skip ahead.
3. Keep correctly sorted cards visible so the result is clear. If a card lands in the wrong basket, return it to its starting spot and leave the current activity ready to retry.
4. Test whether a child can start, place a card, and recover from a miss with sound on and with sound muted. Try a two-handed grip and check that nearby controls never interrupt the activity by accident.

For ages 6–8, add a second sorting rule after the first is understood and show a short label and visible progress between rounds. For ages 9–12, use concise controls and let the learner select a category or difficulty when that choice supports the lesson.

## Caregiver controls and FAQs

Place caregiver settings, billing, and outbound links in caregiver space. The article illustrates gates with arithmetic, a written hold instruction, and a coordinated gesture. Choose an accessible barrier suited to the ages you serve. If ads exist, distinguish them visually from activity controls.

| FAQ topic | Design implication |
| --- | --- |
| Device | Prioritize tablets for children under about 10. Try lap, tabletop, and shared use. Check accidental presses on phones and discoverability with indirect input on laptops. |
| Privacy | Review consent, tracking, and privacy defaults for each release market. Store needed data locally where practical. Use generated nicknames and avoid collecting names, phone numbers, and precise location. The article flags COPPA, EU GDPR and ePrivacy, the UK Children’s Code, Brazil’s LGPD, and Canadian privacy rules as examples to investigate. |
| Purchases | Keep offers and checkout in the caregiver flow. Verify adult authorization and keep urgency and spending prompts out of the activity. |
| Onboarding | Teach the first action through a short demo and immediate practice. Let caregivers handle setup, permissions, and configuration separately. |
| Third-party tools | Inspect what analytics and ad SDKs transmit or use for profiling. Watch for identifiers and tracking across apps. |
| Mascots | Licensed characters bring familiarity and usage constraints. Original mascots give you more control of their voice, behavior, and evolution. |

## Article cover

![Gapsy Studio’s cover illustration shows two children interacting with oversized interface controls.](images/cover.jpg)

[Original cover](https://gapsystudio.com/storage/3232/new-article-ux-for-kids-cover.jpg)
