# Repull::GetAirbnbCheckoutGuide200ResponseDataInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_airbnb_id** | **String** | Repull&#39;s id for the listing&#39;s Airbnb connection. |  |
| **task_type** | **String** | The task, lower-case: gather towels, throw trash, turn things off, lock up, return keys, or additional requests (the free-text request). Same values as &#x60;checkoutTasks[].taskType&#x60; on &#x60;PUT /v1/listings/{id}/content&#x60;. Airbnb may add types: handle unknown values. |  |
| **instructions** | **String** | The host&#39;s note for this task, as guests see it. &#x60;null&#x60; when the task has no note. |  |

## Example

```ruby
require 'repull'

instance = Repull::GetAirbnbCheckoutGuide200ResponseDataInner.new(
  listing_airbnb_id: 98799,
  task_type: return_keys,
  instructions: Please return the keys to the key box.
)
```

