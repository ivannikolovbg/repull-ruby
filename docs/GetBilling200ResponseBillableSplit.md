# Repull::GetBilling200ResponseBillableSplit

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **included_listings** | **Integer** | Count (in &#x60;unit&#x60;) the plan includes at no extra charge. | [optional] |
| **ota_billed** | **Integer** | Channel-connected count billed after the included ones. | [optional] |
| **pms_billed** | **Integer** | PMS-only count billed after the included ones. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetBilling200ResponseBillableSplit.new(
  included_listings: 10,
  ota_billed: 38,
  pms_billed: 14
)
```

