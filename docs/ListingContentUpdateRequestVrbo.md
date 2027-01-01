# Repull::ListingContentUpdateRequestVrbo

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **property_name** | **String** | Vrbo&#39;s internal \&quot;Property name\&quot; — hosts see it, guests never do. Without it Vrbo gets the listing &#x60;title&#x60;. | [optional] |
| **description** | **String** | The Vrbo description, when it differs from the listing&#39;s own &#x60;description&#x60; (at least 200 characters; a paragraph naming another platform is left out, as Vrbo refuses it). Without it Vrbo gets &#x60;description&#x60;, then the summary sections. &#x60;policies.houseRules&#x60; follows it under HOUSE RULES unless it already contains them. | [optional] |
| **story** | [**ListingContentUpdateRequestVrboStory**](ListingContentUpdateRequestVrboStory.md) |  | [optional] |
| **additional_info** | [**ListingContentUpdateRequestVrboAdditionalInfo**](ListingContentUpdateRequestVrboAdditionalInfo.md) |  | [optional] |
| **minimum_age** | **Integer** | Minimum age of the main guest. &#x60;null&#x60; removes it. | [optional] |
| **custom_rules** | **Array&lt;String&gt;** | Vrbo&#39;s own house rules (at most 3, up to 150 characters each, shown in Vrbo&#39;s house rules). The listing&#39;s full &#x60;policies.houseRules&#x60; text follows the Vrbo description under HOUSE RULES (Vrbo has no other free-text place for it), unless the description already contains it. | [optional] |
| **amenities** | **Hash&lt;String, Hash&lt;String, ListingContentUpdateRequestVrboAmenitiesValueValue&gt;&gt;** | Vrbo amenity fields by group and Vrbo field id — the ids Vrbo&#39;s own property editor uses, as &#x60;GET /v1/channels/vrbo/listings/{id}/amenities&#x60; lists them (&#x60;id&#x60;, &#x60;type&#x60;, &#x60;options&#x60;, &#x60;shownWhen&#x60;). A checkbox takes &#x60;true&#x60;/&#x60;false&#x60;; a choice one of its &#x60;options&#x60; (&#x60;\&quot;yes\&quot;&#x60;, &#x60;\&quot;no\&quot;&#x60;, &#x60;\&quot;free\&quot;&#x60;, &#x60;\&quot;8\&quot;&#x60;, …); a description box text. They win over what the listing&#39;s &#x60;amenities&#x60; map to: ticking one option of a Vrbo option group (e.g. &#x60;outdoorSpace:yes:outdoorAreasGroup:balcony&#x60;) un-ticks the options the mapping guessed in that group. Covers amenity descriptions (&#x60;garage:description&#x60;), location and view (&#x60;locationAndView&#x60;), local attractions, check-out instructions (&#x60;checkoutInstructions&#x60;), Wi-Fi speed, dining seats, emergency exit instructions (&#x60;homeSafety.instructions&#x60;) and the rest. Vrbo checks each id and value when it is written and answers per field in the publish job. | [optional] |
| **room_descriptions** | **Hash&lt;String, String&gt;** | Room description by room name (&#x60;rooms[].roomName&#x60;), shown on the Vrbo room of the same name. Vrbo can replace a room description but not clear it. | [optional] |
| **show_exact_location** | **Boolean** | Show guests the exact location (else an area). | [optional] |
| **parking_directions** | **String** | Parking directions in Vrbo&#39;s welcome guide. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ListingContentUpdateRequestVrbo.new(
  property_name: 101 Lakeview,
  description: null,
  story: null,
  additional_info: null,
  minimum_age: 18,
  custom_rules: null,
  amenities: {&quot;outdoor&quot;:{&quot;outdoorSpace&quot;:&quot;yes&quot;,&quot;outdoorSpace:yes:outdoorAreasGroup:balcony&quot;:true,&quot;outdoorSpace:yes:outdoorAreasGroup:balcony:description&quot;:&quot;Two private balconies with mountain views.&quot;},&quot;climateControl&quot;:{&quot;fireplace&quot;:true,&quot;fireplace:description&quot;:&quot;Fireplace in the bright, open living area.&quot;},&quot;checkoutInstructions&quot;:{&quot;lockTheDoors&quot;:true,&quot;instructionOne&quot;:&quot;Please check your belongings before you leave.&quot;}},
  room_descriptions: null,
  show_exact_location: null,
  parking_directions: null
)
```

