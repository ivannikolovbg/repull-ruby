# Repull::GetAirbnbContentReviews200ResponseDataFieldsInnerRepullField

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **name** | **String** |  | [optional] |
| **read** | **String** |  | [optional] |
| **write** | **String** | Where to change the text through Repull, or &#x60;null&#x60; when it is changed in Airbnb. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbContentReviews200ResponseDataFieldsInnerRepullField.new(
  name: houseRules,
  read: GET /v1/channels/airbnb/listings/6250/house-rules,
  write: PUT /v1/channels/airbnb/listings/6250/house-rules
)
```

