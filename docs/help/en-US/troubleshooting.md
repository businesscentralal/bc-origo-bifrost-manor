---
title: Resolve Manor connection and data problems
audience: admin, end-user
keywords: Manor, connection, permissions, empty results
locale: en-us
---

# Resolve Manor connection and data problems

| Symptom | Check and remedy |
| --- | --- |
| Connection disabled | An administrator checks Enabled on Manor Setup after configuring the intended environment. |
| Missing instance or key | Configure Instance and Set API Key for Production/Test. Mock needs neither. Do not paste a key into an error report. |
| 401 or 403 | Ask the administrator to check the API user's access and the named Manor permission in the current contract. A successful ping does not prove access to data. |
| Empty or incomplete list | Check that user's Manor visibility, all relevant pages and filters. Some filters run locally on the returned page; empty results do not always mean there are no later pages. |
| Not found in Mock | The request needs a prepared mock response. Do not switch to Production to resolve a test fixture problem. |
| Connection test fails | Check the intended instance and environment with the administrator. Last Connection Test records the last success, not the latest attempt. |
| A create failed or timed out | Inspect Manor before retrying to avoid a duplicate. Confirm the current contract, project state and user permissions. |
| A rate differs from the final price | Manor applies special terms for clients and projects; a listed rate is not necessarily the billed price. |
| Help does not open with F1 | This unpublished app's help remains in this repository. Open the local help index; publication is deferred to AppSource preparation. |

For required fields, validation errors and retry rules, read the installed operation's contract through `Help.Implementation.Get`. For a missing operation, check the installed app and your Business Central permission sets.

[Set up the connection](manor-setup.md) · [Glossary](glossary.md) · [Help](index.md) · [Íslenska](../is-IS/troubleshooting.md)
