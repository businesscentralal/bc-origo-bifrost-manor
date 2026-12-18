---
title: Setja upp tengingu við Manor
audience: admin
keywords: Uppsetning Manor, API-lykill, heimildir, umhverfi, tilvik
locale: is-is
---

# Setja upp tengingu við Manor

Á síðunni **Uppsetning Manor** stillirðu tengingu fyrir núverandi fyrirtæki í Business Central. Bifröst Foundation og Manor-forritið þurfa að vera uppsett. Þú þarft viðeigandi hlutverk í Foundation og fullar Manor-heimildir (`BIFROST MnrFull ori`). Lesaðgangur (`BIFROST MnrRead ori`) heimilar skoðun uppsetningar og lestur gagna en ekki breytingar á uppsetningu eða lyklum.

## Stofna API-lykil í Manor

1. Biddu kerfisstjóra Manor að opna **stjórnborð Manor** og stofna API-aðgangslykil fyrir notandann sem á að nota tenginguna. Lykillinn er stofnaður í Manor, ekki í Business Central. [API-leiðbeiningar Manor](https://www.manor.is/manor-api) lýsa þessu en tilgreina ekki nánari valmyndaslóð.
2. Farðu yfir heimildir notandans í **Kerfisstjórn → Hlutverk**. Lykillinn notar heimildir þess notanda og sér aðeins þau gögn sem hann má sjá. Listar geta því sýnt hluta gagnanna.
3. Fáðu auðkenni tilviks frá kerfisstjóra Manor fyrir það umhverfi sem á að tengja. Ekki setja auðkennið eða lykilinn í skilaboð, skjámyndir, annála eða hjálpardæmi.

| Heimild í Manor | Hvenær hennar er þörf |
| --- | --- |
| `manage_rates` | Lesa taxta; einnig til að sannreyna tilgreindan tímataxta við skráningu tíma. |
| `manage_activities` | Lesa, stofna eða uppfæra verkþætti. |
| `manage_products` | Lesa eða stofna vörur á verki. |
| `set_alternative_user_of_times` | Stofna tímafærslur. |
| `set_alternative_user_of_expenses` | Skrá kostnað. |
| `manage_inbound_invoices` | Lesa innkaupareikninga. |

Innbyggða hlutverkið **Stjórnandi** nær yfir taxta og reikningagerð. Búðu til sérsniðið hlutverk ef þörf er á. Ekki ganga út frá því að eitt innbyggt hlutverk heimili allar aðgerðir. Sjá [leiðbeiningar Manor um hlutverk](https://adstod.manor.is/is/support/solutions/articles/29000023519). Heppnað tengipróf staðfestir ekki þessar heimildir.

## Velja umhverfi og tilvik

| Umhverfi | Hegðun |
| --- | --- |
| Raunumhverfi (Production) | Tengist því framleiðslutilviki Manor sem er skráð, með lykli þess. |
| Prófunarumhverfi (Test) | Tengist sérstöku prófunartilviki Manor með lykli þess. Valið býr ekki til prófunarumhverfi og breytir ekki framleiðslutilviki í prófunartilvik. Notar sama þjón sem Raunumhverfi. |
| Sýndarumhverfi (Mock) | Notar fyrirfram útbúin svör innan Business Central. Tengist aldrei Manor og þarf hvorki raunverulegt tilvik né lykil. Afritar ekki lifandi gögn. Beiðni án útbúins hermisvars getur skilað því að gögn finnist ekki. |

**Tilvik** auðkennir Manor-umhverfið. Sláðu aðeins inn auðkennið, ekki vefslóð eða slóð. Leyfileg eru bókstafirnir A–Z, tölustafir, bandstrik og undirstrik, að hámarki 100 stafir. Raunumhverfi og Prófunarumhverfi nota sama fasta þjónustuhýsil Manor. Haltu uppsetningu prófunar og framleiðslu aðskildri.

## Stilla Business Central

1. Opnaðu leit í Business Central (**Alt+Q**), leitaðu að **Uppsetning Manor** og opnaðu síðuna. Einnig er hægt að opna hana úr uppsetningu Bifrastar, eða velja **Uppsetning** > **Uppsetning Manor** í valmyndarstikunni á síðunni **Bifröst**.
2. Hafðu **Virkt** ómerkt meðan þú stillir tenginguna. Veldu **Umhverfi**. Fyrir Raunumhverfi eða Prófunarumhverfi skaltu fylla út **Tilvik**.
3. Veldu **Stilla API-lykil** og fylgdu [leiðbeiningunum um API-lykil](manor-api-key.md). **API-lykill til staðar** sýnir aðeins hvort lykill er vistaður.
4. Merktu við **Virkt** þegar uppsetningu er lokið. Ný uppsetning er óvirk og notar Sýndarumhverfi.
5. Biddu aðstoðarmanninn að keyra [Manor.Connection.Test](message-types.md#manorconnectiontest). Heppnað próf uppfærir **Síðasta tengiprófun**. Prófaðu síðan lestur þeirra gagna sem á að nota til að kanna aðgang notandans.

| Reitur eða aðgerð | Merking |
| --- | --- |
| Umhverfi / Tilvik | Velur Manor-umhverfið eins og lýst er hér að ofan. |
| Virkt | Heimilar notkun uppsettu tengingarinnar. |
| API-lykill til staðar | Sýnir hvort lykill er vistaður fyrir fyrirtækið í Business Central; birtir hann aldrei. |
| Síðasta tengiprófun | Tími síðasta heppnaða tengiprófs. Misheppnað próf breytir ekki gildinu. |
| Stilla API-lykil | Opnar reit með huldu innihaldi; staðfesting vistar nýjan lykil í stað þess eldri. |
| Fjarlægja API-lykil | Fjarlægir vistaða lykilinn fyrir fyrirtækið án þess að birta hann. Afturkallar hvorki lykilinn í Manor né eyðir Manor-gögnum. |

Bifröst Manor eyðir aldrei gögnum í Manor. Fullar heimildir og staðfesting samkvæmt samningi aðgerðar eru nauðsynlegar til að stofna viðskiptavini, verk eða verkþætti og skrá reikningsfæranlegar færslur. Sæktu gildandi samning áður en þú skrifar gögn. Leiðréttu tímafærslur, vörur og kostnað í Manor fyrir reikningsfærslu; Bifröst getur hvorki breytt þeim né eytt þeim. Ekki er hægt að skrá akstur eða dagpeninga í gegnum Bifröst.

Næst: [Finndu tiltækar aðgerðir](message-types.md) eða [leystu vandamál við uppsetningu](troubleshooting.md).

[Hjálp](index.md) · [English](../en-US/manor-setup.md)
