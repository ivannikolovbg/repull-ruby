# Repull::ReplyToReview201Response

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** |  | [optional] |
| **platform** | **String** |  | [optional] |
| **pms** | **String** | The PMS the reply went through, when the review came from one. | [optional] |
| **response** | **String** | The reply. Booking.com: as Booking.com holds it after the read-back. | [optional] |
| **reply_status** | **String** | Booking.com: where the reply stands in Booking.com&#39;s moderation — &#x60;pending&#x60; right after sending (Booking.com approves replies before guests see them), &#x60;published&#x60; once approved. Same field as on &#x60;GET /v1/reviews/{id}&#x60;, which keeps it current. | [optional] |
| **reply_status_at** | **Time** | Booking.com: when Booking.com recorded &#x60;replyStatus&#x60; (approval time for &#x60;published&#x60;, send time for &#x60;pending&#x60;). | [optional] |
| **edited** | **Boolean** | Booking.com: &#x60;true&#x60; when the reply replaced one Booking.com had rejected (sent as an edit through the Extranet login). | [optional] |
| **job_id** | **String** | Expedia: the Partner Central job posting the reply. | [optional] |
| **status** | **String** | Expedia: &#x60;queued&#x60; — the reply is being posted through Partner Central. | [optional] |

## Example

```ruby
require 'repull'

instance = Repull::ReplyToReview201Response.new(
  id: null,
  platform: null,
  pms: null,
  response: null,
  reply_status: null,
  reply_status_at: null,
  edited: null,
  job_id: null,
  status: null
)
```

