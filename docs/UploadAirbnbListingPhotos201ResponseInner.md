# Repull::UploadAirbnbListingPhotos201ResponseInner

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The photo id: &#x60;photo_id&#x60; on &#x60;PATCH /photos&#x60;, &#x60;PUT /photos/cover&#x60; and &#x60;DELETE /photos&#x60;, an entry of &#x60;photo_ids&#x60; on &#x60;PUT /photos/order&#x60;, and &#x60;photoAirbnbId&#x60; on &#x60;GET /photos&#x60;. |  |
| **caption** | **String** |  | [optional] |
| **extra_medium_url** | **String** | Airbnb CDN url, medium size. | [optional] |
| **small_url** | **String** | Airbnb CDN url, small size. | [optional] |
| **thumbnail_url** | **String** | Airbnb CDN url, thumbnail size. | [optional] |
| **sort_order** | **Integer** | Position in the tour. | [optional] |
| **category** | **String** | &#x60;LISTING&#x60;, &#x60;ROOM&#x60;, &#x60;LISTING_AMENITY&#x60; or &#x60;ROOM_AMENITY&#x60;. | [optional] |
| **media_id** | **String** | Airbnb&#39;s media id (the part of &#x60;id&#x60; after the underscore). | [optional] |
| **listing_id** | **String** | The Airbnb listing id. | [optional] |
| **room_id** | **String** | The Airbnb room the photo is filed under (&#x60;roomId&#x60; from &#x60;GET /rooms&#x60;), or null. | [optional] |
| **existing** | **Boolean** | &#x60;true&#x60; when Airbnb already had this exact image on the listing: no copy was made and &#x60;id&#x60; is that photo&#39;s. | [optional] |
| **sort_order_error** | **String** | Only when a requested &#x60;sort_order&#x60; could not be set: Airbnb&#39;s reason. The photo was uploaded. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::UploadAirbnbListingPhotos201ResponseInner.new(
  id: 1234567890123456789_1000000001,
  caption: ,
  extra_medium_url: null,
  small_url: null,
  thumbnail_url: null,
  sort_order: 40,
  category: LISTING,
  media_id: 1000000001,
  listing_id: 1234567890123456789,
  room_id: null,
  existing: false,
  sort_order_error: null
)
```

