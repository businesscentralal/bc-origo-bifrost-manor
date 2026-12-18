---
title: Set up the Manor connection
audience: admin
keywords: Manor Setup, API key, permissions, environment, instance
locale: en-us
---

# Set up the Manor connection

Use **Manor Setup** to configure one connection for the current Business Central company. You need Bifröst Foundation and the Manor app, an appropriate Foundation role and the Manor Full role (`BIFROST MnrFull ori`). Read users (`BIFROST MnrRead ori`) can inspect existing setup and run reads; they cannot edit setup or keys.

## Create the API key in Manor

1. Ask the Manor administrator to open the **Manor administration panel** and create an API access key for the intended API user. This is done in Manor, not in Business Central. Manor documents key creation in its [API guide](https://www.manor.is/manor-api); that guide does not give a more specific menu path.
2. Check the user's permissions in **Kerfisstjórn → Hlutverk** (System administration → Roles). The key acts as that user and sees only the records the user may see. A list can therefore be partial.
3. Get the instance identifier from the Manor administrator for the intended environment. Do not put the identifier or key in messages, screenshots, logs or help examples.

| Manor permission | When the user needs it |
| --- | --- |
| `manage_rates` | Read rates; also validate an explicit time rate when recording time. |
| `manage_activities` | Read, create or update project activities (work items). |
| `manage_products` | Read or create project products. |
| `set_alternative_user_of_times` | Create time entries. |
| `set_alternative_user_of_expenses` | Create expenses. |
| `manage_inbound_invoices` | Read inbound (supplier) invoices. |

The built-in **Stjórnandi** role covers rates and invoicing; use a custom role where needed. Do not assume that one built-in role covers every operation. See Manor's [role guide](https://adstod.manor.is/is/support/solutions/articles/29000023519). A successful connection test does not prove these permissions.

## Choose the environment and instance

| Environment | Behaviour |
| --- | --- |
| Production | Connects to the configured Manor production instance with its API key. |
| Test | Connects to a separate Manor test instance with that instance's key. Selecting Test does not create a sandbox or redirect a production instance. The host is the same as Production. |
| Mock | Uses responses prepared inside Business Central. Makes no connection to Manor and needs no real instance or key. It does not copy live data. An unprepared mock request can return not found. |

An **instance** identifies the Manor environment. Enter only its identifier, not a URL or path. It accepts A–Z letters, digits, hyphens and underscores, up to 100 characters. Production and Test both use the fixed Manor service host. Keep test and production configuration separate.

## Configure Business Central

1. In Business Central, choose search (**Alt+Q**), enter **Manor Setup**, and open the page. You can also open it from **Bifrost Setup**, or on the **Bifröst** page choose **Setup** > **Manor Setup** in the menu bar.
2. Leave **Enabled** off while configuring. Select **Environment** and, for Production or Test, enter **Instance**.
3. Choose **Set API Key** and follow [Store or replace the API key](manor-api-key.md). **Has API Key** shows presence only.
4. Turn **Enabled** on when the setup is complete. New setup defaults to disabled and Mock.
5. Ask the assistant to run the connection test described under [Manor.Connection.Test](message-types.md#manorconnectiontest). A successful test updates **Last Connection Test**. Then test a read for the intended resource to check that user's access.

| Field or action | What it means |
| --- | --- |
| Environment / Instance | Select the intended Manor environment as above. |
| Enabled | Allows the configured connection to be used. |
| Has API Key | Indicates whether a key is stored for this Business Central company; never displays it. |
| Last Connection Test | Time of the last successful connection test. A failed test does not replace it. |
| Set API Key | Opens the masked entry dialog; replaces the stored key on confirmation. |
| Clear API Key | Removes the stored key for this company. It does not revoke the key in Manor or delete Manor data. |

Bifröst Manor never deletes data in Manor. Creating clients, projects or activities and recording billable entries requires the Full role and the operation's confirmation controls. Discover the current contract before writing. Correct time entries, products and expenses in Manor before invoicing; Bifröst cannot update or remove them. Bifröst cannot record mileage or per-diem entries.

Next: [Find the available operations](message-types.md), or [resolve a setup problem](troubleshooting.md).

[Help](index.md) · [Íslenska](../is-IS/manor-setup.md)
