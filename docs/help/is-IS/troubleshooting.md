---
title: Leysa vandamál við tengingu og lestur gagna
audience: admin, end-user
keywords: Manor, connection, permissions, empty results
locale: is-is
---

# Leysa vandamál við tengingu og lestur gagna

| Vandamál | Athugun og úrlausn |
| --- | --- |
| Tenging er óvirk | Kerfisstjóri merkir við Virkt á uppsetningarsíðunni þegar rétt umhverfi hefur verið stillt. |
| Tilvik eða lykil vantar | Stilltu Tilvik og notaðu Stilla API-lykil fyrir Raunumhverfi/Prófunarumhverfi. Sýndarumhverfi þarf hvorugt. Ekki setja lykil í villutilkynningu. |
| 401 eða 403 | Biddu kerfisstjóra að kanna aðgang API-notandans og Manor-heimildina sem nefnd er í gildandi samningi. Heppnað tengipróf staðfestir ekki aðgang að gögnum. |
| Listi er tómur eða sýnir aðeins hluta gagna | Kannaðu hvaða gögn notandinn má sjá, síur og allar viðeigandi síður niðurstaðna. Sumar síur eru framkvæmdar staðbundið á móttekinni síðu; tóm niðurstaða útilokar ekki síðari síður. |
| Gögn finnast ekki í Sýndarumhverfi | Beiðnin þarf útbúið hermisvar. Ekki skipta yfir í Raunumhverfi til að leysa vanda í prófunargögnum. |
| Tengipróf mistekst | Kannaðu rétt tilvik og umhverfi með kerfisstjóra. Síðasta tengiprófun sýnir síðasta árangur, ekki síðustu tilraun. |
| Stofnun mistókst eða rann út á tíma | Athugaðu Manor áður en þú reynir aftur til að forðast tvítekningu. Skoðaðu gildandi samning, stöðu verks og heimildir notanda. |
| Taxti er ekki sama og endanlegt verð | Manor beitir sérkjörum viðskiptavina og verka; skráður taxti er ekki endilega reikningsfært verð. |
| Hjálp opnast ekki með F1 | Hjálp óútgefna forritsins er í þessari kóðageymslu. Opnaðu yfirlit hjálpar hér; vefbirting bíður undirbúnings fyrir AppSource. |

Sæktu samning uppsettrar aðgerðar með `Help.Implementation.Get` til að sjá nauðsynlega reiti, villur og reglur um endurtekningu. Ef aðgerð vantar skaltu kanna uppsett forrit og heimildasöfn notandans í Business Central.

[Setja upp tengingu](manor-setup.md) · [Hugtakalisti](glossary.md) · [Hjálp](index.md) · [English](../en-US/troubleshooting.md)
