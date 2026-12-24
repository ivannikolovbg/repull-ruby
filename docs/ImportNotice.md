# Repull::ImportNotice

## Properties

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **code** | **String** |  |  |
| **counts_final** | **Boolean** | Always &#x60;false&#x60;: lists, totals and counts in this response can still grow. |  |
| **message** | **String** |  |  |
| **fix** | **String** |  |  |
| **docs_url** | **String** |  |  |
| **imports** | [**Array&lt;ImportNoticeImportsInner&gt;**](ImportNoticeImportsInner.md) | The running imports in scope of this request. |  |

## Example

```ruby
require 'repull'

instance = Repull::ImportNotice.new(
  code: null,
  counts_final: null,
  message: An import is still running for Airbnb account 477790856 (started 17 minutes ago; listings, reservations, conversations still importing). Lists, totals and counts in this response are not final: items that have not been imported yet are missing, not absent. Read again once the import completes.,
  fix: Follow it on GET /v1/connections/airbnb:477790856/imports or wait for the account.import.completed webhook, then read again. Most accounts finish in 5 to 15 minutes; accounts with hundreds of listings can take an hour or more.,
  docs_url: https://repull.dev/docs/imports,
  imports: null
)
```

