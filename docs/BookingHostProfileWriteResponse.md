# Repull::BookingHostProfileWriteResponse

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **listing_id** | **String** | Repull listing id echoed back. | [optional] |
| **hotel_id** | **String** | Booking.com hotel id of the property. | [optional] |
| **other_hotel_ids** | **Array&lt;String&gt;** | Other Booking.com properties this listing is published under (pass one as &#x60;?hotel_id&#x3D;&#x60;). | [optional] |
| **profile_exists** | **Boolean** | &#x60;false&#x60; when the property has no host profile on Booking.com yet; the fields below are then empty. | [optional] |
| **name_or_company** | **String** | The host&#39;s name, or the company name. | [optional] |
| **is_company_profile** | **Boolean** | &#x60;true&#x60;: a company (name + logo); &#x60;false&#x60;: a person. | [optional] |
| **host_location** | **String** | Whether the host lives at or next to the property. | [optional] |
| **built_date** | **Date** |  | [optional] |
| **renovated_date** | **Date** | Booking.com &#x60;renovating_date&#x60;. | [optional] |
| **renting_since** | **Date** | Since when the property has been rented out (Booking.com &#x60;renting_date&#x60;). | [optional] |
| **photo_url** | **String** | Booking.com&#39;s copy of the host photo or logo. | [optional] |
| **languages_spoken** | **Array&lt;String&gt;** | Booking.com language codes. | [optional] |
| **messages** | [**BookingHostMessages**](BookingHostMessages.md) |  | [optional] |
| **changed** | **Array&lt;String&gt;** | What was written to Booking.com: &#x60;profile&#x60;, &#x60;languagesSpoken&#x60;, &#x60;photo&#x60;, &#x60;messages.&lt;type&gt;.&lt;language&gt;&#x60;. Empty when everything already matched. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::BookingHostProfileWriteResponse.new(
  listing_id: 30084,
  hotel_id: 17319836,
  other_hotel_ids: null,
  profile_exists: null,
  name_or_company: Acme Stays,
  is_company_profile: null,
  host_location: null,
  built_date: Mon Jun 01 00:00:00 UTC 2015,
  renovated_date: null,
  renting_since: null,
  photo_url: null,
  languages_spoken: [en-gb, sv],
  messages: null,
  changed: [&quot;messages.aboutHost.sv&quot;,&quot;profile&quot;]
)
```

