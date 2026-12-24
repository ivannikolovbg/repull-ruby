# Repull::GetReview200Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **account** | [**RecordAccount**](RecordAccount.md) | The connected account this review belongs to. List endpoint. | [optional] |
| **id** | **String** | Internal Repull review id — pass back to &#x60;/v1/reviews/{id}&#x60;. | [optional] |
| **external_id** | **String** | ID in the source channel (Airbnb review id, Booking review id, etc.). Pass as &#x60;review_id&#x60; to the provider reply endpoint. | [optional] |
| **platform** | **String** |  | [optional] |
| **pms** | **String** | The PMS this review was read from (&#x60;guesty&#x60;, &#x60;hostaway&#x60;, &#x60;hospitable&#x60;, …) when it came through one — &#x60;platform&#x60; is still the channel the guest wrote it on, and &#x60;reservationId&#x60; / &#x60;reservationConfirmationCode&#x60; point at the stay. A review that also arrives from a directly connected channel is returned once, as the channel&#39;s copy (&#x60;pms: null&#x60;). A reply (&#x60;POST /v1/reviews/{id}/reply&#x60;) goes through this PMS; &#x60;GET /v1/connect/{provider}&#x60; → &#x60;capabilities.pms.reviews.reply&#x60; says whether it can. &#x60;null&#x60; for a review from a directly connected channel. | [optional] |
| **listing_id** | **String** | Internal Repull listing id the review is attached to. | [optional] |
| **provider_property_id** | **String** | The source channel&#39;s own listing/property id for this review (Booking.com hotel/property id, Airbnb listing id, …). To post a host reply on any channel and connection type, use &#x60;POST /v1/reviews/{id}/reply&#x60;; this id is what the raw &#x60;POST /v1/channels/booking/reviews&#x60; takes as &#x60;property_id&#x60; (official Booking.com connection only). &#x60;null&#x60; when the source listing id has not been mirrored yet. | [optional] |
| **reservation_id** | **String** |  | [optional] |
| **reservation_confirmation_code** | **String** | Channel-side confirmation code for the reservation being reviewed. | [optional] |
| **guest_id** | **String** |  | [optional] |
| **guest_name** | **String** |  | [optional] |
| **reviewer_role** | **String** | Who wrote the review — &#x60;guest&#x60; (about the host/property) or &#x60;host&#x60; (about the guest). | [optional] |
| **rating** | **Float** | Overall rating on the platform&#39;s scale (typically 1..5). May be &#x60;null&#x60; for review types that lack a numeric overall score. | [optional] |
| **categories** | [**Array&lt;ReviewCategory&gt;**](ReviewCategory.md) |  | [optional] |
| **public_review** | **String** | Public-facing review text shown on the listing page. | [optional] |
| **private_feedback** | **String** | Private feedback the reviewer sent only to the host. | [optional] |
| **is_reviewee_recommended** | **Boolean** | Did the reviewer recommend the reviewee? Used for guest-side reviews. | [optional] |
| **response** | [**ReviewResponse**](ReviewResponse.md) |  | [optional] |
| **reply_status** | **String** | Booking.com: where the reply in &#x60;response&#x60; stands in Booking.com&#39;s moderation — &#x60;pending&#x60; (sent, awaiting Booking.com&#39;s approval; guests do not see it yet), &#x60;published&#x60; (approved, shown on Booking.com) or &#x60;rejected&#x60; (Booking.com rejected it; send the edited text with &#x60;POST /v1/reviews/{id}/reply&#x60;). Booking.com gives no reason per rejected reply. Kept current by the review sync. &#x60;null&#x60; when there is no reply, or on channels that publish replies without moderation. | [optional] |
| **reply_status_at** | **Time** | When Booking.com recorded &#x60;replyStatus&#x60;: the approval time for &#x60;published&#x60;, the time the reply was sent for &#x60;pending&#x60; and &#x60;rejected&#x60;. &#x60;null&#x60; when &#x60;replyStatus&#x60; is. | [optional] |
| **submitted_at** | **Time** |  | [optional] |
| **updated_at** | **Time** |  | [optional] |
| **expires_at** | **Time** | When the review window closes (Airbnb has a 14-day window after checkout). | [optional] |
| **hidden** | **Boolean** |  | [optional] |
| **language** | **String** | Detected language (ISO 639-1) of the review body. | [optional] |
| **import_notice** | [**ImportNotice**](ImportNotice.md) |  | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::GetReview200Response.new(
  account: null,
  id: null,
  external_id: null,
  platform: null,
  pms: guesty,
  listing_id: null,
  provider_property_id: null,
  reservation_id: null,
  reservation_confirmation_code: null,
  guest_id: null,
  guest_name: null,
  reviewer_role: null,
  rating: null,
  categories: null,
  public_review: null,
  private_feedback: null,
  is_reviewee_recommended: null,
  response: null,
  reply_status: null,
  reply_status_at: null,
  submitted_at: null,
  updated_at: null,
  expires_at: null,
  hidden: null,
  language: null,
  import_notice: null
)
```

