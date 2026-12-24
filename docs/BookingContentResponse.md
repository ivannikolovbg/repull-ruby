# Repull::BookingContentResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **type** | **String** |  |  |
| **property_id** | **String** |  |  |
| **room_id** | **String** | Echoed when &#x60;room_id&#x60; was sent. | [optional] |
| **source** | **String** | Present only for Extranet-connected properties. | [optional] |
| **read_at** | **Time** | When the data was read off the Extranet. Extranet-connected properties only. | [optional] |
| **facilities** | [**Array&lt;BookingContentFacility&gt;**](BookingContentFacility.md) | &#x60;type&#x3D;facilities&#x60;. | [optional] |
| **policies** | [**Array&lt;BookingContentPolicy&gt;**](BookingContentPolicy.md) | &#x60;type&#x3D;policies&#x60;. Null for an Extranet property whose cancellation policies have not been read yet (its &#x60;rules&#x60; may already be there). | [optional] |
| **rules** | [**BookingContentRules**](BookingContentRules.md) | &#x60;type&#x3D;policies&#x60;, Extranet-connected properties only. | [optional] |
| **photos** | **Array&lt;Hash&lt;String, Object&gt;&gt;** | &#x60;type&#x3D;photos&#x60;: every photo of the property (or of the room with &#x60;room_id&#x60;), across all of Booking.com&#39;s pages. | [optional] |
| **truncated** | **Boolean** | &#x60;type&#x3D;photos&#x60;: present only when Repull could not read every page of the photo list; &#x60;photos&#x60; then holds the pages read so far and &#x60;truncatedReason&#x60; says why. | [optional] |
| **truncated_reason** | **String** | &#x60;type&#x3D;photos&#x60;, with &#x60;truncated&#x60;: why the list stopped early (page limit reached, a page Booking.com failed to serve, or a next-page link Repull would not follow). | [optional] |
| **description** | **Hash&lt;String, Object&gt;** | &#x60;type&#x3D;description&#x60;. | [optional] |
| **settings** | **Hash&lt;String, Object&gt;** | &#x60;type&#x3D;settings&#x60;. | [optional] |
| **contacts** | **Array&lt;Hash&lt;String, Object&gt;&gt;** | &#x60;type&#x3D;contacts&#x60;. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingContentResponse.new(
  type: null,
  property_id: null,
  room_id: null,
  source: null,
  read_at: null,
  facilities: null,
  policies: null,
  rules: null,
  photos: null,
  truncated: null,
  truncated_reason: null,
  description: null,
  settings: null,
  contacts: null
)
```

