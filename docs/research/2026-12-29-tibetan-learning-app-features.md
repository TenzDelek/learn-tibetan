# Research: which features should a Tibetan-learning iPhone app have?

Date: 2026-12-29

Two research passes, each run by a background agent against primary sources where possible:

- **Part A** — existing Tibetan-learning apps, who the learners are, Tibetan-specific teaching challenges, what works in language apps, and open data.
- **Part B** — what Apple's platforms can and cannot do with Tibetan (`bo` / `Tibt`).

Anything marked **unverified** could not be confirmed from a primary source. The feature plan built on this research is summarised at the end.

---

# Part A — Learners, existing apps and teaching practice

**Limits of this research.** Google Play listings and Reddit could not be loaded, so Android reviews and community complaints are missing. The CTA Baseline Study PDF was too large to open, so its figures are second-hand. App Store dates often omit the year; those are marked "year inferred".

## A1. Existing apps and resources

### Learning apps (iOS)

| App | Features | Audience | Price | Last update | Complaints |
|---|---|---|---|---|---|
| [Tibetan (Rabten Stiftung)](https://apps.apple.com/us/app/id1268315991) | Script step by step, 600+ sound files; paid modules for suffixes/prefixes, super/subscripts, spoken and written Tibetan | Dharma-leaning beginners | Free + 3 × $1.99 | v6.0, 07/2023 | "It just looks like freezing on ios 18"; purchases not restorable across devices; 3.5★ (15) |
| [Bojang](https://apps.apple.com/us/app/id6752509504) | 31 topics, 560 words, photos, Lhasa or Kham voices, 8 games, XP, streaks, leaderboards | Heritage, Dharma, travellers | Free | v2.29.0, Dec 20 (year inferred 2026); 1.0 was 09/2025 | None visible (1 rating) |
| [Gangkar](https://apps.apple.com/us/app/id6765496914) | Speaking path (hear, say, build phrase), script lessons with tracing and stroke-by-stroke demo, streaks, weekly leaderboard | Heritage ("grew up hearing Tibetan at home"), Dharma | Free | v1.0.6, Dec 15 (year inferred 2026) | None; reviewers want more lessons. Only 126 words at v1.0.4; solo developer |
| [Tibetan Language Learning App](https://apps.apple.com/us/app/id6741183899) | Vocabulary, grammar, listening, spelling-bee games | General | Free | v1.3.18, Nov 19 (year not shown) | Wants spelling hints and slower pacing (2 ratings) |
| [Speak Tibetan with Audio](https://apps.apple.com/us/app/id1559428714) | Alphabet through stacks, phrasebook with audio | Diaspora, travellers, scripture readers | Free, ads | 05/2021 | "an ad plays loudly over top the speaker"; "None of the audios were working"; 2.2★ (9) |
| [learn Tibetan (kids)](https://apps.apple.com/us/app/id6761299748) | 30 letters, balloon game, quiz, mascot | Children 4+ | $2.99/mo or $14.99/yr; 10 letters free | v1.1, Jun 11 (year not shown) | No ratings |
| [Tibetan Alphabet Learning](https://apps.apple.com/app/id6772270461) | 30 consonants only, male/female recorded audio, offline | Heritage families, kids | Free | Jun 2 (year inferred 2026) | None |
| [Tibetan Visual Dictionary](https://apps.apple.com/app/id1016075085) | 40 photo categories, Tibetan/English/Chinese, study games | Diaspora families, Dharma, Chinese speakers | Audio paywalled: $2.99/mo, $19.99/yr, $49.99 lifetime | v5.4, Oct 13 (year not shown) | None (4 ratings) |
| [Tibetan Words & Writing](https://apps.apple.com/app/id1362407967) | Stroke-by-stroke handwriting, Wylie | General | $2.99 | v1.6, Mar 20 (year not shown) | "It's a complete rip-off" |
| [uTalk Tibetan](https://utalk.com/en/plans/tibetan) | Native voices, games, record-yourself, offline | Travellers | Subscription (page showed ₹329/mo list price) | Not shown | Word counts and "Lhasa" label unverified |

### Mainstream platforms

- **Memrise:** user-made word lists only; Tibetan is not among its 23 official courses ([Memrise](https://www.memrise.com/en/learn-tibetan)).
- **Mango:** no Tibetan ([Mango](https://mangolanguages.com/available-languages)).
- **Drops:** no Tibetan among 56 languages ([Drops](https://languagedrops.com/languages)).
- **Duolingo:** unverified; its course list would not load and no evidence of a course was found.
- **Anki:** a "Tournadre – Manual of Standard Tibetan (Vocab)" deck is listed second-hand ([Sakya Research](https://sakyaresearch.org/blogs/29)); current availability unverified.

### Dictionaries

- **[Monlam Grand Dictionary](https://apps.apple.com/app/id6753943640):** free, offline, Tibetan–Tibetan and both English directions, TTS in Lhasa, Amdo and Kham, community corrections; 4.7★ (20).
- **[myTibetan](https://apps.apple.com/app/id1436723937):** 21 bundled dictionaries, sentence analysis, offline; 4.9★ (74). Aimed at translators and practitioners.
- **[Tibetan Dictionary (Phurba)](https://apps.apple.com/app/id418873951):** last updated 07/2019. One reviewer: "I was not able to find any features that at least showed me how to pronounce the terms."
- **[Steinert Tibetan-English Dictionary](https://github.com/christiansteinert/tibetan-dictionary):** web and Android only, about 60 dictionaries; code is GPL v2/v3.
- **[Digital Vajra dictionary](https://apps.apple.com/app/id6770274201):** 15 corpora, but carries ads and a tracking label.

### Courses and textbooks

- **Manual of Standard Tibetan:** 41 lessons (dialogue, vocabulary, grammar, exercises), Lhasa speech "as used in Tibet and in the diaspora", $95 ([Penguin Random House](https://www.penguinrandomhouse.com/books/isbn/9781559391894), [Cambridge Language Centre](https://www.langcen.cam.ac.uk/resources/langt/data/ti_107.html)).
- **Tibetan Language Institute:** "focus mostly on Classical Tibetan", for Dharma students; Level I is 10 weeks on Zoom for $150 ([TLI](https://www.tibetanlanguage.org/learn-tibetan/), [Level I](https://www.tibetanlanguage.org/product/tibetan-level-1-course/)).
- **LTWA:** basic, intermediate and higher-intermediate classes, using its Lhasa-dialect textbook ([LTWA](https://tibetanlibrary.org/regular-tibetan-language-courses/)).
- **Nitartha:** live Zoom colloquial courses, e.g. $200 for a term (figures from 2023–24 search results, not re-checked).
- **Esukhia:** Tibetan-only immersion; textbooks, storybooks and games ([esukhia.online](https://esukhia.online/)). Licence of the teaching materials unverified.
- **Basic Tibetan (MSU):** open textbook with embedded audio, CC BY-NC 4.0 ([MSU](https://openbooks.lib.msu.edu/basictibetan/front-matter/introduction/)).
- **CU Boulder Beginning Tibetan:** free and self-paced. Its author said in 2023: "There is certainly nothing really digitally interactive out there for Tibetan language learners" ([CU Boulder](https://www.colorado.edu/asmagazine/2023/10/10/preserving-culture-learning-endangered-language)).

### The gap

- **Well served:** dictionary lookup, the 30 consonants (at least three apps), and themed vocabulary games.
- **Missing or weak:**
  - **Spelling to pronunciation.** No app teaches reading beyond single letters (stacks, prefixes, suffixes, root letter) except Rabten, which is stale and freezing, and Gangkar, which is tiny.
  - **Grammar.** No listing mentions evidentials or honorifics.
  - **Review scheduling.** No listing mentions spaced repetition.
  - **Kids.** Children's content stops at letters and a few word categories.
  - **Reliable audio.** Broken or paywalled audio is the top complaint.
- **Caution:** the "nothing exists" claim is dated. Bojang and Gangkar launched in 2025–26 and ship weekly; the open space is depth, not presence.

## A2. Who the learners are

- **Diaspora size.** The 2009 CTA survey counted 127,935 exiles, 94,203 of them in India ([Wikipedia, secondary](https://en.wikipedia.org/wiki/Tibetan_diaspora)). CTA said in 2020 the population was split roughly 50-50 between South Asia and elsewhere (search summary of [tibet.net](https://tibet.net/?p=159420), not opened). Over 26,700 Tibetan Americans were estimated in 2020, most in Queens, then Minnesota ([Wikipedia, citing the CTA study](https://en.wikipedia.org/wiki/Tibetan_Americans)).
- **Heritage children.** North America has 24 US and 5 Canadian weekend schools, about 1,500–2,000 children and about 150 mostly volunteer teachers. The community is "highly disturbed at the pace Tibetan children are becoming more and more ignorant about their language" ([Office of Tibet](https://tibetoffice.org/weekend-tibetan-school), dated 2016).
- **Transmission.** A 2025 study of Amdo families in France found the heritage language "is thus inherited less from the parents than from the wider community"; children speak Central-based "Common" Tibetan, which is not mutually intelligible with their parents' Amdo ([Simon 2025](https://www.mdpi.com/2226-471X/10/11/271), four families).
- **Dharma students.** They want to "read and translate Dharma texts and prayers" ([TLI](https://www.tibetanlanguage.org/learn-tibetan/)).
- **Variety taught.** Lhasa/Central Tibetan "is even regarded as the lingua franca… of overseas Tibetan diasporic communities" ([Zhang 2024, JIPA](https://www.cambridge.org/core/journals/journal-of-the-international-phonetic-association/article/central-tibetan-lhasa/0197AD5BAEC950B7421FC21F39DFB8B5)). LTWA and the Manual both teach it.
- **Script.** Uchen is the printed form; Ume is everyday handwriting ([Wikipedia](https://en.wikipedia.org/wiki/Tibetan_script)). Every course surveyed starts with Uchen.
- **Romanisation.** Wylie is the scholarly transliteration; THL Simplified Phonetic (Germano and Tournadre, 2003) is for pronunciation ([Wikipedia, secondary](https://en.wikipedia.org/wiki/THL_Simplified_Phonetic_Transcription)).

## A3. Tibetan-specific challenges

- **Inventory.** 30 consonants with inherent /a/ and four written vowel signs. Five letters can be prefixes, three superscripts, four subscripts, ten suffixes, two second suffixes ([Wikipedia, citing Daniels and Bright](https://en.wikipedia.org/wiki/Tibetan_script)).
- **Spelling and sound.** The orthography is "historically conservative… reflects Old Tibetan phonology"; *Bod* is pronounced [pʰø̀ʔ] ([Wikipedia, citing Kiaer 2020](https://en.wikipedia.org/wiki/Lhasa_Tibetan)). MSU calls phonology "often a stumbling block for beginners" ([MSU](https://openbooks.lib.msu.edu/basictibetan/front-matter/introduction/)).
- **Root letter.** MSU teaches explicit rules, e.g. "In words with two letters without vowels, the first letter is always the root letter" ([MSU 2.3](https://openbooks.lib.msu.edu/basictibetan/chapter/2-3/)).
- **Dictionary order.** Sorting is by main consonant, then superscript, prefix, subscript, vowel, suffix, and "requires an analysis of the syllables" ([BDRC](https://www.bdrc.io/blog/2022/03/30/sorting-out-tibetan-alphabetical-order/)). Collation rules are in Unicode CLDR since October 2021; Esukhia publishes MIT sort code ([Esukhia](https://github.com/Esukhia)).
- **Spell-aloud (jor lok).** Emory teaches "Tibetan spelling and pronunciation in the traditional Jor Lok system" with audio ([Emory](https://languagecenter.emory.edu/languages/tibetan.html)). The step-by-step mechanics are unverified; the detailed source returned a 404.
- **Tones.** "Two lexical tones based on overall pitch height"; four- to eight-tone analyses also exist ([Zhang 2024](https://www.cambridge.org/core/journals/journal-of-the-international-phonetic-association/article/central-tibetan-lhasa/0197AD5BAEC950B7421FC21F39DFB8B5)). Tones are unwritten but "can usually be correctly predicted by the archaic spelling" ([Wikipedia, uncited there](https://en.wikipedia.org/wiki/Tibetan_script)).
- **Registers.** Vernacular (phal skad), honorific (zhe sa), literary (yig skad) and religious (chos skad) ([Wikipedia](https://en.wikipedia.org/wiki/Lhasa_Tibetan)). Literary and colloquial pronunciations of the same word differ ([Zhang 2024](https://www.cambridge.org/core/journals/journal-of-the-international-phonetic-association/article/central-tibetan-lhasa/0197AD5BAEC950B7421FC21F39DFB8B5)).
- **Verbs.** Three evidential categories (personal, factual, testimonial), e.g. *yod* / *yod-pa-red* / *'dug* ([Wikipedia, citing Hill 2013 and Tournadre](https://en.wikipedia.org/wiki/Lhasa_Tibetan)).
- **Textbook sequence.** MSU and LTWA both go:
  1. Consonants and vowels.
  2. Suffixes, superscripts and root-letter identification.
  3. Subjoined and prefix letters.
  4. Themed dialogues with grammar.
  5. Honorifics (LTWA's higher-intermediate level).

  Rabten's paid modules follow the same order ([MSU](https://openbooks.lib.msu.edu/basictibetan/front-matter/introduction/), [LTWA](https://tibetanlibrary.org/regular-tibetan-language-courses/), [Rabten](https://apps.apple.com/us/app/id1268315991)).

## A4. What works in language apps

- **Spacing.** A meta-analysis of 317 experiments found the optimal gap grows with the retention interval ([Cepeda et al. 2006](https://pubmed.ncbi.nlm.nih.gov/16719566/)).
- **Retrieval.** Repeated testing, not restudy, drove one-week recall of Swahili pairs ([Karpicke and Roediger 2008](https://profiles.wustl.edu/en/publications/the-critical-importance-of-retrieval-for-learning/)). Practice testing and distributed practice were the two "high utility" techniques of ten reviewed ([Dunlosky et al. 2013](https://www.psychologicalscience.org/journals/pspi/1529100612453266/), via secondary summaries).
- **Scheduling algorithms.**
  - SM-2 (Wozniak, 1990): intervals of 1 day, 6 days, then previous × E-Factor ([SuperMemo](https://super-memory.org/english/ol/sm2.htm)).
  - FSRS grew from Ye, Su and Cao, KDD 2022 (DOI [10.1145/3534678.3539081](https://doi.org/10.1145/3534678.3539081), via search summary).
  - Anki: "With FSRS, users have to do fewer reviews than with Anki's default algorithm to achieve the same retention level" ([Anki docs](https://docs.ankiweb.net/faqs/what-spaced-repetition-algorithm)).
  - An MIT-licensed Swift package supports FSRS-5 and FSRS-6 ([swift-fsrs](https://github.com/open-spaced-repetition/swift-fsrs)).
- **Handwriting.** Adults learning Arabic letters learned faster and generalised better by handwriting than by typing or watching (Wiley and Rapp 2021, via [Johns Hopkins](https://hub.jhu.edu/2021/07/07/handwriting-more-effectively-teaches-reading-skills-brenda-rapp/); 42 participants).
- **What script apps do.** Duolingo uses character charts, finger tracing and sound-to-symbol matching ([Duolingo](https://blog.duolingo.com/learning-other-writing-systems/)). Drops Scripts shows "exactly how to draw each character" stroke by stroke ([Drops](https://languagedrops.com/scripts)). Skritter offers a "Handwriting feedback & stroke order guide" plus spaced review ([Skritter](https://skritter.com/)).
- **Audio variety.** Multi-talker perceptual training gave g ≈ 0.96 on perception and g = 0.49–0.66 on production, with weak long-term retention ([Uchihara et al. 2024](https://www.cambridge.org/core/journals/applied-psycholinguistics/article/does-perceptual-high-variability-phonetic-training-improve-l2-speech-production-a-metaanalysis-of-perceptionproduction-connection/E38D8F5CE65DC708137B0E95F97C6BC7)).
- **Pronunciation feedback.** ASR feedback: g = 0.69 across 15 English-learning studies, strongest with explicit correction ([Ngo, Chen and Lai 2024](https://www.cambridge.org/core/journals/recall/article/effectiveness-of-automatic-speech-recognition-in-eslefl-pronunciation-a-metaanalysis/A915444CF252B61D14961D2FE733822D), via search summary). Shadowing helps comprehensibility; evidence on individual sounds is inconclusive (an Oxford MSc review, weak source).
- **Graded reading.** d = 0.46 against controls and 0.71 pre-post across 34 studies ([Nakanishi 2015](https://files.eric.ed.gov/fulltext/EJ1078389.pdf)).
- **Gamification, for.** Small positive effects: g = .49 cognitive, .36 motivational, .25 behavioural ([Sailer and Homner 2020](https://link.springer.com/article/10.1007/s10648-019-09498-w)). Duolingo reports 7-day streakers are "3.6 times more likely to complete their course" (company data, correlational; [Duolingo](https://blog.duolingo.com/how-duolingo-streak-builds-habit)).
- **Gamification, against.** Users drop off after a broken streak, less so if it can be repaired (Silverman and Barasch 2023, via [CU Boulder](https://www.colorado.edu/business/faculty-research/2023/04/19/or-track-how-broken-streaks-affect-consumer-decisions)). Fixation on game elements "wastes users' precious time and negatively impacts their learning performance" ([Mogavi et al. 2022](https://arxiv.org/abs/2203.16175)).

## A5. Open data and licences

| Resource | Use | Licence | Commercial app? |
|---|---|---|---|
| [Esukhia Corpora](https://github.com/Esukhia/Corpora) | Children's-story speech, 1.2M-word Nanhai corpus, 84k parallel sentences | CC BY 4.0 per README (GitHub API reports no detected licence) | Yes, with attribution |
| [Esukhia standards](https://github.com/Esukhia/standards) | Frequency lists by level: A0 300 lemmas, A1 500, A2 1,000, up to C2 16,000; CEFR can-do statements | GPL-3.0 | Copyleft; treat as blocking until checked |
| [bophono](https://github.com/Esukhia) | Spelling-to-phonetics engine, several dialects | MIT | Yes (Python; needs porting) |
| [botok](https://github.com/OpenPecha/Botok) | Word segmentation | Apache-2.0 | Yes |
| [NICT-Tib1](https://openslr.org/158/) | 33.5 h read Lhasa speech, 20 speakers | CC BY 4.0 | Yes |
| [84000 glossaries](https://84000.co/tools-for-translators) | Tibetan–Sanskrit–English Dharma terms | CC BY per search summary; terms page returned 404 | Unverified |
| [Steinert dictionary data](https://github.com/christiansteinert/tibetan-dictionary) | About 60 dictionaries | "THE COPYRIGHT OF THE DICTIONARY DATA IS WITH THE RESPECTIVE AUTHORS" | No blanket right |
| Rangjung Yeshe, Monlam dictionaries | Core lexicons | No licence found | Ask permission |
| [Wiktionary via kaikki](https://kaikki.org/dictionary/Tibetan/index.html) | 3,511 Tibetan words, JSONL | Not stated on page | Unverified |
| [Meta MMS TTS (bod)](https://huggingface.co/facebook/mms-tts-bod) and [MMS ASR](https://huggingface.co/facebook/mms-1b-all) | Central Tibetan speech synthesis and recognition | CC BY-NC 4.0 | No |
| [Whisper](https://github.com/openai/whisper) | Lists `"bo": "tibetan"` ([tokenizer](https://raw.githubusercontent.com/openai/whisper/main/whisper/tokenizer.py)) | MIT | Yes; Tibetan accuracy unverified |
| [MonlamAI Bo-voice](https://huggingface.co/datasets/MonlamAI/Bo-voice-v1.0.0) | 8,367 clips including 1,367 of children's speech | None stated | No, until licensed |
| [OpenPecha tibetan_voice](https://huggingface.co/datasets/openpecha/tibetan_voice) | Speech data | "other" | No, until clarified |
| [Monlam AI API](https://raw.githubusercontent.com/MonlamAI/monlamai-API/main/README.md) | Translation, OCR, speech | Placeholder "[Specify your license here]" (search summary) | No |
| Mozilla Common Voice | — | CC0 | No Tibetan data: `bo` is registered but not open for contributions and absent from release 28.0 ([languages API](https://commonvoice.mozilla.org/api/v1/languages), [per-language hours](https://datahub.io/commons/mozilla-common-voice)) |

## A6. Features the evidence supports

### First version

1. **Script-to-reading path beyond the 30 letters:** vowels, stacks, suffixes, prefixes, root-letter drills, in textbook order. This is the clearest gap (A1) and the universal sequence (A3).
2. **Syllable breakdown view:** each syllable shown as prefix, superscript, root, subscript, vowel and suffix, with pronunciation and spell-aloud audio. It addresses the spelling–sound gap and root-letter lookup (A3); bophono's MIT rules can seed it (A5).
3. **Tracing with stroke order.** Handwriting beats typing for new scripts, and Duolingo, Drops and Gangkar already do it (A4, A1).
4. **Recorded native audio, Lhasa/Common Tibetan first, more than one voice.** Audio is the top complaint (A1), Lhasa is the diaspora lingua franca (A2), and open TTS is non-commercial or unlicensed (A5).
5. **FSRS review with recall-style exercises.** The evidence is strong, swift-fsrs is MIT, and no competitor advertises it (A4, A1).
6. **Tibetan script first, with a THL phonetics toggle and Wylie optional** (A2).
7. **Offline, no ads over audio, restorable purchases.** Each maps to a quoted complaint (A1).
8. **A streak with freeze or repair, and no leaderboard yet** (A4).

### Later

- **Evidential copulas and honorific pairs.** Textbooks place these after reading (A3); no app covers them (A1).
- **Graded read-along stories with tap-to-gloss.** Extensive-reading evidence (A4) plus the Esukhia CC BY story corpus (A5).
- **Record-and-compare, then ASR feedback** once a licensed model is validated (A4, A5).
- **In-app dictionary with root-letter ordering**, after securing data permission (A5).
- **Kids mode and weekend-school class tools.** 29 schools and 1,500–2,000 children, with content that stops at letters (A2, A1).
- **Amdo and Kham voices, Ume handwriting, a classical/Dharma track** (A2, A1).

---

# Part B — Tibetan on Apple platforms

Apple gives you correct Tibetan text rendering, a built-in keyboard and basic locale formatting, but no speech, OCR, translation or on-device LLM support, and the openly licensed Tibetan TTS models are all non-commercial.

## Read first

- **Current OS generation is iOS 27 / Xcode 27.** Apple's release feed shows iOS 27.3.1 (21 Dec 2026), iOS 27.4 beta 1, and Xcode 27.3 (14 Dec 2026) ([Apple releases](https://developer.apple.com/news/releases/)). Every API cited below was introduced in iOS 26 or earlier.
- **Local probes ran on a Mac, not an iPhone.** Lines marked "local probe" came from small Swift scripts on the development Mac (macOS 26.5.1, Xcode 26.6). They are indicative only; re-run each on an iOS device.
- **The local line-height result depends on the Mac's settings.** Its preferred languages include Tibetan; that was overridden per run to compare behaviours.

## B1. Text rendering and fonts

**System fonts**
- iOS ships Kailasa (Regular and Bold) as a system font. Kokonor is a system font on macOS but only downloadable on iOS ([Apple system fonts list](https://developer.apple.com/fonts/system-fonts/); [macOS 27 fonts](https://support.apple.com/en-us/127491)).
- Which iOS release first shipped Kailasa is unverified from Apple.
- Local probe: Core Text falls back to Kailasa from Helvetica and to Kokonor from the macOS system UI font. Which face the iOS system font falls back to must be checked on device.

**Shaping**
- Tibetan needs only standard OpenType features: `ccmp`, `abvs`, `blws`, `abvm`, `blwm`, plus optional `calt`, `liga`, `kern`, `mkmk`. Script tag is `tibt` ([Microsoft Tibetan spec](https://learn.microsoft.com/en-us/typography/script-development/tibetan)).
- Local probe: Core Text shaped `བསྒྲུབས` (7 UTF-16 units) into 4 glyphs. Swift's `String.count` is also 4, so one stack is one `Character`. Apple publishes no statement on Tibetan shaping correctness, so that part is unverified beyond the probe.

**Line height and clipping**
- Since iOS 17 the system "automatically adjust[s] the line height in UILabel or UITextField" based on the device's preferred languages. This applies only to text styles: "Custom fonts will continue to use their fixed line heights." `clipsToBounds` clips protruding ascenders and descenders. The session names only Thai and Hindi ([WWDC23 session 10058](https://developer.apple.com/videos/play/wwdc2023/10058/)).
- `typesettingLanguage(_:)` (iOS 17+) makes "line height, line breaking and spacing … respect the script used for that language" ([SwiftUI docs](https://developer.apple.com/documentation/swiftui/view/typesettinglanguage(_:isenabled:)-4ldzm)). The UIKit form is `label.traitOverrides.typesettingLanguage` ([WWDC24 session 10185](https://developer.apple.com/videos/play/wwdc2024/10185/)).
- Local probe, the key finding: with preferred languages set to `en-US` only, a `.body` Tibetan `Text` got the Latin line height (16 pt). Adding `.typesettingLanguage(.init(languageCode: .tibetan))` raised it to 21 pt, and `.largeTitle` went from 31 to 43 pt.
- With `bo` in the preferred languages, all text including Latin got 21 pt. So Tibetan is covered by the dynamic line-height mechanism, but a learner on an English-language device gets no extra room unless the app sets the typesetting language itself.
- Bundled fonts carry very large built-in line heights. Local probe at 17 pt:

| Font | Line height | Ratio to font size |
|---|---|---|
| Kailasa | 22.0 pt | 1.29× |
| Kokonor | 28.5 pt | 1.67× |
| Noto Serif Tibetan | 47.9 pt | 2.82× |
| BabelStone Tibetan | 51.1 pt | 3.01× |

- SwiftUI's `lineHeight(_:)` modifier (iOS 26+) is the control for this ([docs](https://developer.apple.com/documentation/swiftui/view/lineheight(_:))). Dynamic Type behaviour with tall stacks was not tested.

**Line breaking**
- U+0F0B tsheg "is always required to be a potentially breaking character"; U+0F0C is the non-breaking form; "a shay of any description may never start a new line" ([Unicode 18.0 ch. 13](https://www.unicode.org/versions/Unicode18.0.0/core-spec/chapter-13/)).
- UAX #14 classes: U+0F0B is BA, U+0F0C is GL, U+0F0D is EX ([UAX #14](https://www.unicode.org/reports/tr14/)).
- The standard also recommends U+00A0 rather than U+0020 for spaces inside Tibetan text ([Unicode 17.0 ch. 13](https://www.unicode.org/versions/Unicode17.0.0/core-spec/chapter-13/)).
- Local probe: `CTTypesetterSuggestLineBreak` broke only after tsheg or shad.

**Bundleable fonts**

| Font | Style | Licence | Source |
|---|---|---|---|
| Noto Serif Tibetan (variable, wght 100–900) | Uchen | OFL 1.1 | [google/fonts metadata](https://github.com/google/fonts/tree/main/ofl/notoseriftibetan), [notofonts/tibetan](https://github.com/notofonts/tibetan) |
| Jomolhari | Uchen (Bhutanese) | OFL 1.0, reserved font name | [google/fonts OFL.txt](https://github.com/google/fonts/tree/main/ofl/jomolhari) |
| Uchen (DDC Uchen) | Uchen | OFL | [google/fonts metadata](https://github.com/google/fonts/tree/main/ofl/uchen) |
| BabelStone Tibetan / Tibetan Slim | Uchen, wide stack coverage | OFL 1.1 | [BabelStone](https://www.babelstone.co.uk/Fonts/Tibetan.html) |
| Tibetan Machine Uni | Uchen | GPL per Debian's copyright file; font-exception status unverified, so avoid bundling | [Debian copyright](https://metadata.ftp-master.debian.org/changelogs/main/f/fonts-tibetan-machine/stable_copyright) |
| Qomolangma family (includes Ume styles Betsu, Drutsa, Chuyig, Tsumachu, Tsutong, Tsuring) | Uchen and Ume | "Free for non-commercial use" per a secondary source; primary licence text unverified | [DigitalTibetan](https://digitaltibetan.github.io/DigitalTibetan/docs/tibetan_fonts.html) |
| Monlam fonts | Uchen and Ume | Unverified: the MonlamAI font repo has no licence file, and an AUR package says "Apache" (third-party packaging) | [MonlamAI/monlam-font](https://github.com/MonlamAI/monlam-font), [AUR](https://aur.archlinux.org/packages/ttf-lobsang-monlam) |

- No Ume (cursive) font with a verified open licence was found. Treat Ume as needing written permission, or teach it through images or commissioned vector artwork.
- Noto Serif Tibetan v2.001 misrenders `དྡྷི`; Google Fonts ships v2.103 ([DigitalTibetan](https://digitaltibetan.github.io/DigitalTibetan/docs/tibetan_fonts.html)).

**Unicode basics**
- Block is U+0F00–U+0FFF. Python's Unicode 15.1 data shows 211 assigned code points.
- Stacks have no virama: a head letter (U+0F40–0F6C) is followed directly by subjoined letters (U+0F90–0FBC). Order is head, subjoined, a-chung U+0F71, vowel, then modifiers ([Unicode 17.0 ch. 13](https://www.unicode.org/versions/Unicode17.0.0/core-spec/chapter-13/); [Microsoft spec](https://learn.microsoft.com/en-us/typography/script-development/tibetan)).
- U+0F84 is for Sanskrit transliteration only. U+0FBA–0FBC and U+0F6A are fixed-form variants.
- Normalization gotchas, confirmed with Python `unicodedata` and Swift:
  - NFC decomposes rather than composes 17 characters: U+0F43, 0F4D, 0F52, 0F57, 0F5C, 0F69, 0F73, 0F75, 0F76, 0F78, 0F81, 0F93, 0F9D, 0FA2, 0FA7, 0FAC, 0FB9.
  - Vowel marks get reordered by combining class (0F71 = 129, 0F72/7A–7D/80 = 130, 0F74 = 132). For example `0F40 0F74 0F72` becomes `0F40 0F72 0F74`.
  - U+0F77 and U+0F79 are deprecated and change only under NFKC. NFKC also turns U+0F0C into U+0F0B, losing the non-breaking property.
  - Swift `==` uses canonical equivalence (`"\u{0F43}" == "\u{0F42}\u{0FB7}"` is true), but byte-level keys, hashes and SQLite lookups do not. Normalise content once at import.

## B2. Keyboard input

- iOS 27 lists "Tibetan" (and "Dzongkha") under QuickType Keyboard language support. Tibetan is absent from Autocorrection, Predictive Typing, Multilingual Typing and QuickPath ([iOS 27 feature availability](https://www.apple.com/ios/feature-availability/)).
- macOS lists three layouts: Tibetan (Otani), (QWERTY) and (Wylie) ([macOS feature availability](https://www.apple.com/macos/feature-availability/)). The iOS page lists a single entry; which layouts appear on device must be checked in Settings.
- Since when: iOS 4.2 (November 2010) according to secondary sources only ([DigitalTibetan](https://digitaltibetan.github.io/DigitalTibetan/docs/mobile_tibetan.html)). Unverified from Apple.
- On the built-in keyboard, stacking is manual with a "stack" key, and some letters sit behind Shift ([DigitalTibetan iOS guide](https://digitaltibetan.github.io/DigitalTibetan/docs/configuration_ios.html)). A reported bug duplicates stacked letters during hardware Wylie input ([DigitalTibetan](https://digitaltibetan.github.io/DigitalTibetan/docs/mobile_tibetan.html)).
- Implications for the app:
  - Users must add the keyboard themselves; an app cannot install it.
  - `UITextInputMode.activeInputModes` can detect it, but it is a required-reason API that needs a `PrivacyInfo.xcprivacy` entry ([docs](https://developer.apple.com/documentation/uikit/uitextinputmode/activeinputmodes)).
  - Overriding `UIResponder.textInputMode` can pre-select Tibetan if installed ([docs](https://developer.apple.com/documentation/uikit/uiresponder/textinputmode)).
  - For beginner exercises, use an in-app input view via `UIResponder.inputView` ([docs](https://developer.apple.com/documentation/uikit/uiresponder/inputview)), or plain SwiftUI tile buttons.
  - A system-wide keyboard extension (`UIInputViewController`) is unnecessary for a learning app ([docs](https://developer.apple.com/documentation/uikit/uiinputviewcontroller)).

## B3. Text-to-speech

**Apple**
- No Tibetan voice. Tibetan is absent from the "VoiceOver, Live Speech, Read & Speak" and Siri voice lists ([iOS 27 feature availability](https://www.apple.com/ios/feature-availability/)).
- Runtime check is `AVSpeechSynthesisVoice.speechVoices()` ([docs](https://developer.apple.com/documentation/avfaudio/avspeechsynthesisvoice/speechvoices())). Local probe: 180 voices, none `bo*`; `AVSpeechSynthesisVoice(language: "bo")` returned nil.

**Open models**

| Model | Licence | Notes | Source |
|---|---|---|---|
| Meta MMS-TTS `facebook/mms-tts-bod` | CC-BY-NC 4.0 | VITS, 36.3M params, 16 kHz, single speaker, takes raw Tibetan script (`is_uroman: false`) | [model card](https://huggingface.co/facebook/mms-tts-bod), [fairseq MMS README](https://github.com/facebookresearch/fairseq/blob/main/examples/mms/README.md) |
| ONNX export of the same | CC-BY-NC 4.0 | About 114 MB | [teahouselanguages/mms-tts-bod-onnx](https://huggingface.co/teahouselanguages/mms-tts-bod-onnx) |
| k2-fsa/OmniVoice | Weights CC-BY-NC | Zero-shot, lists `bo`, `adx`, `khg`; Tibetan quality unverified | [model card](https://huggingface.co/k2-fsa/OmniVoice) |
| OpenPecha / Monlam-affiliated fine-tunes | None declared, so unverified | Not safely usable without permission | [openpecha on HF](https://huggingface.co/openpecha) |

- MMS also lists Amdo (`adx`), Khams (`khg`) and Dzongkha (`dzo`) for both TTS and ASR ([MMS coverage](https://dl.fbaipublicfiles.com/mms/misc/language_coverage_mms.html)).
- On-device is technically feasible: sherpa-onnx (Apache-2.0, iOS and Swift API) documents converting MMS-TTS models ([sherpa-onnx MMS](https://k2-fsa.github.io/sherpa/onnx/tts/mms.html)). The blocker is the non-commercial licence, which rules out a paid or subscription app.
- Monlam AI offers Tibetan TTS and STT as a web product; its page shows no developer API, pricing or model licence ([monlam.ai](https://monlam.ai/)).

**Commercial cloud**
- Azure Speech: no `bo` locale anywhere on its TTS/STT language page ([Azure language support](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/language-support?tabs=tts)). Azure Translator does support `bo` for text ([Translator languages](https://learn.microsoft.com/en-us/azure/ai-services/translator/language-support)).
- Google Cloud TTS: no Tibetan on its voices page ([Google TTS voices](https://docs.cloud.google.com/text-to-speech/docs/list-voices-and-types)).
- Chinese vendors (iFlytek, Alibaba, Tencent): unverified.

**Recommendation:** bundle pre-recorded native-speaker audio, played with AVFoundation. Be careful with "open" audio sets: `Valendir/tibetan-dict-audio` (CC-BY-4.0) is mostly synthesised and keeps only 10 native Lhasa recordings ([dataset card](https://huggingface.co/datasets/Valendir/tibetan-dict-audio)).

## B4. Speech recognition

**Apple**
- No Tibetan. `SFSpeechRecognizer.supportedLocales()` "supports the same locales that are supported by the keyboard's dictation feature" ([docs](https://developer.apple.com/documentation/speech/sfspeechrecognizer/supportedlocales())), and Tibetan is not in the Dictation list ([iOS 27 feature availability](https://www.apple.com/ios/feature-availability/)).
- The newer API exposes `SpeechTranscriber.supportedLocales` and `DictationTranscriber.supportedLocales` (iOS 26+) ([docs](https://developer.apple.com/documentation/speech/speechtranscriber/supportedlocales)).
- Local probe: `SFSpeechRecognizer` had 63 locales with no `bo` and returned nil for `bo`; `SpeechTranscriber` had 30 locales and `DictationTranscriber` 54, neither with `bo`.

**Alternatives**
- **Stock Whisper:** has a `bo` token ([tokenizer.py](https://github.com/openai/whisper/blob/main/whisper/tokenizer.py)), MIT licence. In the paper's training statistics Tibetan appears only under translation (186 hours) and not in the speech-recognition column. No Tibetan row was found in the paper's evaluation tables ([Whisper paper, Fig. 11](https://arxiv.org/pdf/2212.04356)). Treat it as unreliable for Tibetan transcription.
- **Fine-tunes (self-reported, narrow test sets):**
  - `billingsmoore/tibetan-asr-nict-tib1-whisper-small`, Apache-2.0, CER 0.1185, labelled a "research checkpoint, not a production model" ([card](https://huggingface.co/billingsmoore/tibetan-asr-nict-tib1-whisper-small)).
  - `GarchenArchive/whisper-large-v3-turbo-tibetan-buddhist`, Apache-2.0, CER 0.133 on Dharma teachings and 0.381 on a different speaker ([card](https://huggingface.co/GarchenArchive/whisper-large-v3-turbo-tibetan-buddhist)).
- **MMS ASR** `facebook/mms-1b-all`: includes `bod`, 1B params, CC-BY-NC 4.0 ([card](https://huggingface.co/facebook/mms-1b-all)).
- **Monlam / OpenPecha:** models carry no declared licence. The `openpecha/tibetan-voice-benchmark` dataset is MIT (7.36 hours) ([card](https://huggingface.co/datasets/openpecha/tibetan-voice-benchmark)); `openpecha/tibetan_voice` is "other" ([card](https://huggingface.co/datasets/openpecha/tibetan_voice)).
- **Common Voice:** no Tibetan. `bo` is absent from Scripted Speech v28.0 (296 locales) and Spontaneous Speech v6.0 ([cv-dataset](https://github.com/common-voice/cv-dataset)).
- **Open corpora:**
  - NICT-Tib1: 33.5 hours, Lhasa, CC BY 4.0 ([OpenSLR 158](https://www.openslr.org/158/)).
  - TIBMD@MUC: 84 hours, multi-dialect, CC BY-SA 4.0 ([OpenSLR 124](https://www.openslr.org/124/)).
  - XBMU-AMDO31: 31 hours, Amdo, CC BY-SA 4.0 ([OpenSLR 133](https://www.openslr.org/133/)).
- **Cloud:** AssemblyAI markets a Tibetan speech-to-text API; accuracy unverified ([AssemblyAI](https://www.assemblyai.com/languages/tibetan)).
- **On-device:** WhisperKit (MIT) loads custom fine-tuned Whisper models converted to Core ML with whisperkittools ([WhisperKit](https://github.com/argmaxinc/WhisperKit)).

**Pronunciation scoring** is not realistic for a first version. There is no Apple API, Azure has no `bo` locale, and the best open models sit at roughly 12–38% CER on native speech, with learner speech untested. Record-and-compare is the pragmatic option: record with `AVAudioRecorder`, which also provides level metering, or `AVAudioEngine` for processing ([docs](https://developer.apple.com/documentation/avfaudio/avaudiorecorder)), then play back against the native clip with an optional waveform.

## B5. Handwriting

- **PencilKit:** `PKDrawing.strokes` gives `PKStroke` values; `PKStrokePath` offers `interpolatedPoints(in:by:)`, `interpolatedLocation(at:)` and a Bézier conversion (iOS 14+) ([PKStroke](https://developer.apple.com/documentation/pencilkit/pkstroke-swift.struct), [PKStrokePath](https://developer.apple.com/documentation/pencilkit/pkstrokepath-swift.struct), [PKDrawing](https://developer.apple.com/documentation/pencilkit/pkdrawing-swift.struct)). That is enough to compare a learner's stroke count, order, direction and distance against reference paths.
- **Stroke-order demos:** animate SwiftUI `Path` with `trim(from:to:)` ([docs](https://developer.apple.com/documentation/swiftui/shape/trim(from:to:))). That page was not fetched during the research.
- **Vision OCR:** no Tibetan. The runtime list comes from `RecognizeTextRequest.supportedRecognitionLanguages` ([docs](https://developer.apple.com/documentation/vision/recognizetextrequest/supportedrecognitionlanguages)). Local probe returned 30 languages, none Tibetan. Live Text does not list Tibetan either ([iOS 27 feature availability](https://www.apple.com/ios/feature-availability/)).
- **Scribble:** no Tibetan (same page, "Apple Pencil: Scribble").
- **Stroke-order dataset:** none found. GitHub repository searches for "tibetan stroke order" and variants returned nothing relevant, and there is no Tibetan equivalent of KanjiVG or Make Me a Hanzi. A research database (MRG-OHTC, ICPR 2016) is mentioned in the literature, but its availability and licence are unverified. Plan to author stroke paths in-house for the 30 consonants, 4 vowel signs and common stacks, checked by a calligraphy teacher.

## B6. Other platform facts

**Not available for Tibetan**
- **Translation framework:** check with `LanguageAvailability().supportedLanguages` and `status(from:to:)` ([docs](https://developer.apple.com/documentation/translation/languageavailability)). Local probe: 38 languages, `bo→en` returned `.unsupported`. Bundle your own glosses.
- **Foundation Models:** the model works "in any language that Apple Intelligence supports", and Tibetan is not on that list ([Apple docs](https://developer.apple.com/documentation/foundationmodels/supporting-languages-and-locales-with-foundation-models); [Apple Intelligence languages](https://support.apple.com/en-us/121115)). Local probe: `supportsLocale(Locale(identifier: "bo"))` is false.
- **App Store metadata:** Tibetan is not among the App Store localisation languages ([App Store localizations](https://developer.apple.com/help/app-store-connect/reference/app-information/app-store-localizations/)).
- **iOS system language:** Tibetan is not one ([iOS 27 feature availability](https://www.apple.com/ios/feature-availability/)). Whether iOS lets users add Tibetan as a preferred language, so a `bo` localisation in the app would be picked up, is unverified. macOS does allow it.
- **Tibetan calendar:** `Calendar.Identifier` has no Tibetan (Phugpa/Tsurphu) case ([docs](https://developer.apple.com/documentation/foundation/calendar/identifier-swift.enum)).

**Partial support**
- **NaturalLanguage:** `NLLanguage.tibetan` exists since iOS 12 ([docs](https://developer.apple.com/documentation/naturallanguage/nllanguage/tibetan)). Local probe: language recognition returned `bo` with confidence 1.0. The word tokenizer split at every tsheg, so it gives syllables rather than words (`སློབ་སྦྱོང` becomes two tokens). The sentence tokenizer did not split at shad, and there are no word embeddings or lemma schemes.
- **Locale formatting** (local probe): `bo`, `bo_CN`, `bo_IN` exist. Month and weekday names are in Tibetan, Tibetan digits work via `bo@numbers=tibt`, and collation with `Locale(identifier: "bo")` gave correct dictionary order. Number spell-out fell back to English.

**Language-independent and available**
- **WidgetKit:** suitable for word-of-the-day and streak widgets, within a dynamic per-widget daily reload budget ([docs](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date)).
- **Live Activities:** end after 8 hours and leave the Lock Screen after at most 12 ([docs](https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities)). They fit an in-progress session timer, not a persistent streak.
- **SwiftData with CloudKit:** needs the iCloud and Background Modes capabilities, no unique constraints, optional relationships, and an additive-only production schema ([docs](https://developer.apple.com/documentation/swiftdata/syncing-model-data-across-a-persons-devices)).
- **StoreKit 2:** `SubscriptionStoreView` is available from iOS 17 ([docs](https://developer.apple.com/documentation/storekit/subscriptionstoreview)).

## B7. Summary

| Capability | Native for Tibetan? | Recommended approach |
|---|---|---|
| Rendering and stack shaping | Yes (Kailasa; device check still owed) | Use system rendering; bundle an OFL font for a consistent look |
| Line height for tall stacks | Partial | Set `.typesettingLanguage(.init(languageCode: .tibetan))` on Tibetan text; use `lineHeight(_:)` with bundled fonts; never clip |
| Line breaking at tsheg | Yes (local probe) | Rely on the system; use U+00A0 or U+0F0C where a break is not wanted |
| Open Uchen fonts | n/a | Noto Serif Tibetan, Jomolhari, Uchen, BabelStone Tibetan (all OFL) |
| Open Ume fonts | No verified open licence | Get written permission or use commissioned artwork |
| String handling | Partial | Normalise at import; do not rely on NFC to compose; use `Character` for stacks |
| System keyboard | Yes, layouts unverified on iOS | Offer in-app tiles for beginners; system keyboard optional |
| Autocorrect and prediction | No | Do your own answer checking against normalised strings |
| TTS (`AVSpeechSynthesizer`) | No | Bundled native-speaker recordings |
| Open or cloud TTS | Non-commercial only; none found at Azure or Google | Avoid in a paid app unless a licence is negotiated |
| ASR (Speech framework) | No | Leave out of the first version |
| Third-party ASR | Partial, research-grade | Experimental later feature via WhisperKit with a fine-tune; check licences |
| Pronunciation scoring | No | Record-and-compare with AVFoundation |
| Vision OCR, Live Text, Scribble | No | No camera or handwriting-recognition features |
| Handwriting tracing | Framework yes, data no | Strokes compared with self-authored reference paths |
| Stroke-order dataset | None found | Author it in-house |
| Translation framework | No | Bundled dictionary and glosses |
| NaturalLanguage | Partial | Language ID and syllable splitting only; bundled lexicon for words |
| Foundation Models | No | English-side features only, or skip |
| Locale formatting | Partial | Use `Locale(identifier: "bo")`; hand-write number words |
| Tibetan calendar | No | Custom implementation or omit |
| App Store localisation | No | Store listing in supported languages |
| In-app Tibetan UI | Unverified on iOS | Check on device; consider an in-app language switch |
| Widgets, Live Activities, SwiftData + CloudKit, StoreKit 2 | Yes | Use as normal |

## B8. Still open

These need an iOS device or a rights holder:

- Re-run every runtime check on device: voices, speech locales, Vision languages, Translation, Foundation Models, fallback font, and `typesettingLanguage` behaviour.
- Inspect which Tibetan keyboard layouts iOS actually offers, on screen and with a hardware keyboard.
- Confirm whether Tibetan can be added as a preferred language on iOS.
- Get licence terms in writing for Monlam fonts and models, Qomolangma fonts, and OpenPecha models.
- Confirm Dynamic Type behaviour with tall stacks at the largest accessibility sizes.

---

# Decisions taken from this research

Owner's choices: all learner types in one app; script and reading first, then spoken Lhasa Tibetan; lessons and audio written and recorded by the owner; small, free, offline iPhone MVP with no accounts.

**Version 1:** reading path in textbook order (consonants → vowels → suffixes → superscripts and root letter → subscripts → prefixes → whole words); syllable breakdown view; tracing with stroke order; recorded audio at normal and slow speed; recall-style exercises; FSRS review queue; about 150–200 everyday words and phrases with a phonetic toggle; progress map and a repairable streak; no typing required.

**Later:** record-and-compare; evidentials and honorifics; graded stories; root-letter dictionary; kids mode; Amdo/Kham voices, Ume, classical track; iPad, sync, widgets.

**Ruled out for now:** automatic pronunciation scoring, synthetic voice, camera scanning, handwriting recognition, automatic translation — none are supported for Tibetan on iOS, and the open models are research-grade or non-commercial.

**Technical:** SwiftUI, minimum iOS 26, bundled Noto Serif Tibetan (OFL 1.1) with explicit line height and Tibetan typesetting language, bundled JSON content and audio, SwiftData for on-device progress, `swift-fsrs` for scheduling.
