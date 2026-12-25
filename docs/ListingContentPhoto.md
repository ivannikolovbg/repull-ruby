# Repull::ListingContentPhoto

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **url** | **String** |  | [optional] |
| **thumbnail_url** | **String** |  | [optional] |
| **caption** | **String** |  | [optional] |
| **category** | **String** |  | [optional] |
| **width** | **Integer** |  | [optional] |
| **height** | **Integer** |  | [optional] |
| **sort_order** | **Integer** |  | [optional] |
| **room_id** | **Integer** | The listing room the photo is in (&#x60;rooms[].id&#x60;), or &#x60;null&#x60;. | [optional] |
| **tags** | **Array&lt;String&gt;** | The photo&#39;s channel-neutral tags, or &#x60;null&#x60; when none were set. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingContentPhoto.new(
  url: null,
  thumbnail_url: null,
  caption: null,
  category: null,
  width: null,
  height: null,
  sort_order: null,
  room_id: 7101,
  tags: [&quot;exterior&quot;]
)
```

