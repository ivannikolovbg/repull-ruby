# Repull::ListingContentUpdateRequestPhotosInnerOneOf

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **url** | **String** | Hosted image URL (http/https). |  |
| **thumbnail_url** | **String** |  | [optional] |
| **caption** | **String** |  | [optional] |
| **category** | **String** |  | [optional][default to &#39;property&#39;] |
| **width** | **Integer** |  | [optional] |
| **height** | **Integer** |  | [optional] |
| **sort_order** | **Integer** | Explicit position; defaults to the array index. | [optional] |
| **source_url** | **String** | Provenance URL; defaults to &#x60;url&#x60;. | [optional] |
| **room_id** | **String** | A string, like every Repull id (a number is accepted too). One of the listing&#39;s rooms (&#x60;rooms[].id&#x60; of &#x60;GET /v1/listings/{id}?include&#x3D;rooms&#x60;); &#x60;null&#x60; or omitted &#x3D; no room. A room this same request adds has no id yet: add it first, then assign photos. An id that is not one of the listing&#39;s rooms is refused with &#x60;422 invalid_params&#x60; naming &#x60;photos[i].roomId&#x60;. On publish: Airbnb puts the photo in that room (the photo tour); Booking.com puts it in the listing&#39;s room gallery and adds the room type&#39;s tag; Expedia puts it on the room type. See https://repull.dev/docs/create-a-listing#photo-rooms-tags. | [optional] |
| **tags** | **Array&lt;String&gt;** | What the photo shows, in channel-neutral tags. &#x60;null&#x60; or omitted &#x3D; none set (each channel keeps its own tags); &#x60;[]&#x60; &#x3D; none. An unknown tag is refused with &#x60;422 invalid_params&#x60; naming &#x60;photos[i].tags[j]&#x60;. On publish: Booking.com gets the matching photo tag ids (sending &#x60;tags&#x60; replaces the photo&#39;s Booking.com tags); Expedia puts property-level tags (exterior, pool, view…) on the property; tiket.com picks the image category; Airbnb and Vrbo have no photo tags, which the publish result says in &#x60;warnings&#x60;. See https://repull.dev/docs/create-a-listing#photo-rooms-tags. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingContentUpdateRequestPhotosInnerOneOf.new(
  url: null,
  thumbnail_url: null,
  caption: null,
  category: null,
  width: null,
  height: null,
  sort_order: null,
  source_url: null,
  room_id: 7101,
  tags: [&quot;exterior&quot;]
)
```

