# UX improvement backlog

Add ideas from any batch under **New suggestions**. A single line is enough. Move a task to **Design first** or **Refine next** when you prioritize it. Check it off after Figma review and link the approved frame. Implementation comes later.

## New suggestions

```md
- [ ] **Screen name** — Describe what should be easier for the child.
  - Observed behavior or screenshot (optional)
  - Idea to try in Figma (optional)
```

## Design first

- [ ] **Map and level introduction** — Show the first-completion coin reward before play.
  - **Observed** — The map and **Hadiah setelah kuis** showed 35 XP but omitted the 10 coins.
  - **Try** — Show the configured amount beside XP. For example, “10 koin saat pertama kali selesai.”
  - **Check** — Cover first play, pending confirmation and replay. Mark collected coins, keep any remaining XP visible and omit the offer for zero-coin levels.

- [ ] **Quiz results** — Separate coins earned in this quiz from the available balance.
  - **Observed** — “Koinmu sekarang 10” showed the balance. Starting from zero made it look like the amount earned.
  - **Try** — Start with 20 coins. Show “+10 koin” beside the XP award and “Koinmu sekarang 30” below it. Only show a gain confirmed for this attempt. Another device can also change the balance.
  - **Check** — Cover an improved replay, a first finish with 0 XP and an offline result. For pending confirmation, try “Kuis tersimpan. Kami akan memeriksa koinmu saat ada internet.”

- [ ] **Perjalananku and quiz results** — Make progress and new stickers easier to find.
  - **Observed** — A small XP medal opened **Kemajuanku**. “2 lencana baru!” gave no hint that two stickers were ready.
  - **Try** — Label the medal **Kemajuanku**. Offer **Lihat 2 stiker baru** when stickers unlock.
  - **Check** — Keep **Kembali ke peta** as the main action. Show where Back leads from the sticker book.

## Refine next

- [ ] **Toko aksesori** — Make items easier to scan and explain unavailable purchases.
  - **Observed** — The crown was below the first screen on iPhone and barely visible on Pixel. The disabled hat button gave no reason.
  - **Try** — Group each accessory, name, price and action in a shorter row. With 10 coins and a 20-coin hat, show “Perlu 10 koin lagi”.
  - **Check** — Give offline purchases a separate explanation such as “Perlu internet untuk membeli.” Keep **Pakai** and **Lepas** available for owned items.

- [ ] **Purchase confirmation** — Show how many coins will remain after buying.
  - **Observed** — The bow dialog showed the cost. The child had to calculate the remaining balance.
  - **Try** — Show “Kamu akan memakai semua koinmu.” or “Koinmu akan tersisa 5.” After purchase, show “Pita sudah jadi milikmu!” beside **Pakai pita**.
  - **Check** — Keep the companion preview, **Gunakan 10 koin** and **Batal**. Let the child choose whether to wear the item after buying it.

- [ ] **Kemajuanku** — Make the current streak, personal best and coin balance easy to distinguish.
  - **Observed** — “1 hari berturut-turut” and “Rekor 1 hari” appeared side by side. The balance sat underneath in the same panel.
  - **Try** — Label **Hari berturut-turut**, **Rekor** and **Koin** separately. Reuse the shop’s coin icon.
  - **Check** — Show a two-day streak with a seven-day best. Keep the friendly completion message. After a gap, try “Selamat datang kembali! Yuk, mulai lagi.”

## Batch 13 review tasks

- [ ] Walk through first completion, replay and offline return. Check that the child can tell what they earned and what they can spend.
- [ ] Ask a child to find the sticker book and shop without pointing out the XP medal. Ask how many coins would remain after buying the bow.
- [ ] Check bow, hat and crown placement on Rubi, Bilu and Luna.
- [ ] Check phone and tablet layouts, rotation, safe areas and 200% text. Keep primary actions at least 56 logical pixels high with 12 between them. Make status clear without relying on color.

## Batch 13 preview notes

On 17 December 2026, we played **Kebun jeruk** as Dara on an iPhone 17 Pro simulator with Rubi and a Pixel 8 emulator with Bilu. A perfect first quiz earned 35 XP, 10 coins, a one-day streak and two stickers. Canceling kept all 10 coins. Confirming spent them once. We checked only the bow on Rubi and Bilu, including removal and re-equipping in simulated offline mode.

The suggestions come from a walkthrough. We haven’t tested them with children. The Indonesian copy is a draft.

[Active Zhafir 6.3 foundations](https://www.figma.com/design/Z1qNlKUv5LuWaCrTjK921B/Zhafir?node-id=159-85341) · [Current reward rules](../README.md#check-a-childs-progress)
