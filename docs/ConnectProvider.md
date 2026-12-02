# Repull::ConnectProvider

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | Stable identifier passed back to /select-provider and used in /v1/connect/{provider} routes. |  |
| **display_name** | **String** |  |  |
| **category** | **String** | Category — OTAs are listing marketplaces; PMSes are property management systems; apps are tools that work on the workspace&#39;s data (PriceLabs). |  |
| **connect_pattern** | **String** | How the host is connected. &#x60;oauth&#x60;: provider-side consent screen. &#x60;credentials&#x60;: hosted form collects API keys. &#x60;activation&#x60;: push-only handshake. &#x60;claim&#x60;: connectivity-provider designation in the channel&#39;s Extranet (Booking.com). &#x60;extranet&#x60;: the host signs in with their Booking.com Extranet user. &#x60;key&#x60;: an app — the hosted page shows a key the host pastes into the app, and the session completes on the app&#39;s first call. |  |
| **status** | **String** | Pickers should hide / disable &#x60;coming-soon&#x60; cards. &#x60;beta&#x60; cards are clickable but show a Beta pill. &#x60;request-only&#x60; is a PMS Repull doesn&#39;t connect yet, listed only with &#x60;includeRequestOnly&#x60;: picking it collects the host&#39;s access details for the Repull team, and the session ends as &#x60;requested&#x60; instead of connecting. |  |
| **logo_url** | **String** | Logo URL — Clearbit stand-in until self-hosted SVGs land. |  |
| **description** | **String** |  |  |
| **docs_url** | **String** |  |  |
| **aliases** | **Array&lt;String&gt;** | Optional friendly aliases the picker&#39;s search box can match. | [optional] |
| **requires_partner_app** | **Boolean** | PMS providers Repull has no app of its own for (Tokeet): hosts connect only through your own partner app on that PMS, added under Partner apps on your repull.dev Connect page (https://repull.dev/dashboard/connect#partner-apps). Without one, the hosted picker shows the card as \&quot;Partner app needed\&quot; and &#x60;select-provider&#x60; refuses it. Omitted when false. See https://repull.dev/docs/connect/partner-apps. | [optional] |
| **migration_capabilities** | **Hash&lt;String, Object&gt;** | PMS providers: what Repull Migrate can carry across, per entity — &#x60;{ read: { listings: { level, notes }, … }, write: { … } }&#x60; with &#x60;level&#x60; &#x60;full&#x60; | &#x60;partial&#x60; | &#x60;none&#x60;. &#x60;null&#x60; for channels (OTAs). | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ConnectProvider.new(
  id: airbnb,
  display_name: Airbnb,
  category: null,
  connect_pattern: null,
  status: null,
  logo_url: null,
  description: OAuth consent — host approves access in one click.,
  docs_url: https://repull.dev/docs/channels/airbnb,
  aliases: [&quot;airbnb&quot;,&quot;abnb&quot;],
  requires_partner_app: true,
  migration_capabilities: null
)
```

