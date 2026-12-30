# Repull::GetCard200ResponseAllOfRevealsInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **created_at** | **Time** | When the link (or PCI session) was created. |  |
| **created_by** | **String** | Who asked for it: &#x60;apiKey:&lt;id&gt;&#x60;, &#x60;user:&lt;id&gt;&#x60; (dashboard) or &#x60;pci_session&#x60;. |  |
| **kind** | **String** |  |  |
| **scopes** | **Array&lt;String&gt;** |  |  |
| **opened_at** | **Time** | When the link was used; &#x60;null&#x60; if never opened. |  |
| **opened_by_ip** | **String** | The IP address that opened it. |  |
| **cvc_shown** | **Boolean** | Whether this view showed the security code (shown once per card). |  |

## Example

```ruby
require 'repull'

instance = Repull::GetCard200ResponseAllOfRevealsInner.new(
  created_at: null,
  created_by: apiKey:412,
  kind: null,
  scopes: null,
  opened_at: null,
  opened_by_ip: null,
  cvc_shown: null
)
```

