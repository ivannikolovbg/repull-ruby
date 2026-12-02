# Repull::ExpediaCreatePropertyRequestProperty

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **check_in_out** | [**ExpediaPropertyUpdateCheckInOut**](ExpediaPropertyUpdateCheckInOut.md) |  | [optional] |
| **payment_methods** | [**ExpediaPropertyUpdatePaymentMethods**](ExpediaPropertyUpdatePaymentMethods.md) |  | [optional] |
| **parking** | [**ExpediaPropertyUpdateParking**](ExpediaPropertyUpdateParking.md) |  | [optional] |
| **cancellation_policy** | [**ExpediaPropertyUpdateCancellationPolicy**](ExpediaPropertyUpdateCancellationPolicy.md) |  | [optional] |
| **regulatory** | [**Array&lt;ExpediaPropertyUpdateRegulatoryInner&gt;**](ExpediaPropertyUpdateRegulatoryInner.md) | Local registration and licence fields, as Partner Central names them for the property&#39;s jurisdiction (e.g. &#x60;registration_number.VACATION_RENTAL.REGISTRATION_NUMBER.ROOM_ID\#{roomTypeId}&#x60;). &#x60;{roomTypeId}&#x60; is replaced per room type. | [optional] |
| **name** | **String** |  |  |
| **property_type** | **String** |  | [optional][default to &#39;condo&#39;] |
| **address** | [**ExpediaCreatePropertyRequestPropertyAllOfAddress**](ExpediaCreatePropertyRequestPropertyAllOfAddress.md) |  |  |
| **currency** | **String** |  |  |
| **languages** | **Array&lt;String&gt;** |  | [optional] |
| **legal_entity** | [**ExpediaCreatePropertyRequestPropertyAllOfLegalEntity**](ExpediaCreatePropertyRequestPropertyAllOfLegalEntity.md) |  |  |
| **room_types** | [**Array&lt;ExpediaRoomTypeInput&gt;**](ExpediaRoomTypeInput.md) | Units across all room types must total 2 or more. |  |
| **photos** | [**Array&lt;ExpediaCreatePropertyRequestPropertyAllOfPhotosInner&gt;**](ExpediaCreatePropertyRequestPropertyAllOfPhotosInner.md) |  | [optional] |
| **tax** | [**ExpediaCreatePropertyRequestPropertyAllOfTax**](ExpediaCreatePropertyRequestPropertyAllOfTax.md) |  |  |
| **close_inventory** | **Boolean** | Keep every night closed until sync is turned on, so nothing sells before the units are mapped. | [optional][default to true] |
| **publish** | **Boolean** | Submit for Expedia&#39;s review when done. | [optional][default to true] |

## Example

```ruby
require 'repull'

instance = Repull::ExpediaCreatePropertyRequestProperty.new(
  check_in_out: null,
  payment_methods: null,
  parking: null,
  cancellation_policy: null,
  regulatory: null,
  name: Sable Ridge Resort,
  property_type: null,
  address: null,
  currency: CAD,
  languages: null,
  legal_entity: null,
  room_types: null,
  photos: null,
  tax: null,
  close_inventory: null,
  publish: null
)
```

