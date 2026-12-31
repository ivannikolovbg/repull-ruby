# Repull::TransactionsApi

All URIs are relative to *https://api.repull.dev*

| Method | HTTP request | Description |
| ------ | ------------ | ----------- |
| [**get_transaction_statement**](TransactionsApi.md#get_transaction_statement) | **GET** /v1/transactions/{id}/statement | Download the original payout statement |
| [**list_transactions**](TransactionsApi.md#list_transactions) | **GET** /v1/transactions | List transactions &amp; payments (unified ledger) |
| [**refresh_transactions**](TransactionsApi.md#refresh_transactions) | **POST** /v1/transactions/refresh | Refresh the transactions ledger from the channels |


## get_transaction_statement

> File get_transaction_statement(id, opts)

Download the original payout statement

Downloads the channel's ORIGINAL payout statement — the authoritative settlement record a host reconciles against — for a payout transaction. `{id}` is the payout `transactionId` (e.g. `booking_payout_1234567890_bank_transfer`). Repull serves the stored bytes itself (no channel session), so unlike the channel's own link it never expires or leaks a session. PDF by default; pass `?format=csv` for the CSV remittance. Returns `404` when no statement was captured for the payout (e.g. an upcoming payout, or a channel that has none). A statement is the channel's original document and cannot be redacted, so it is served only when every booking it lists is on an active listing: `404 not_found` when the payout paid only bookings on listings inactive in Repull (the ledger does not serve that payout either), and `403 listing_inactive` (with `reason: \"statement_covers_inactive_listings\"`) when it also paid some on active listings (the ledger shows those only).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::TransactionsApi.new
id = 'id_example' # String | The payout transaction id (`transactionId`).
opts = {
  x_schema: 'my-app-schema', # String | Apply a custom or built-in schema to transform the response. Built-in: `native` (default), `calry`, `calry-v1`. Custom: any schema name created via `POST /v1/schema/custom`. Unknown / inactive schema names fall back to `native`.
  format: 'pdf' # String | Statement format.
}

begin
  # Download the original payout statement
  result = api_instance.get_transaction_statement(id, opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling TransactionsApi->get_transaction_statement: #{e}"
end
```

#### Using the get_transaction_statement_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(File, Integer, Hash)> get_transaction_statement_with_http_info(id, opts)

```ruby
begin
  # Download the original payout statement
  data, status_code, headers = api_instance.get_transaction_statement_with_http_info(id, opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => File
rescue Repull::ApiError => e
  puts "Error when calling TransactionsApi->get_transaction_statement_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **id** | **String** | The payout transaction id (&#x60;transactionId&#x60;). |  |
| **x_schema** | **String** | Apply a custom or built-in schema to transform the response. Built-in: &#x60;native&#x60; (default), &#x60;calry&#x60;, &#x60;calry-v1&#x60;. Custom: any schema name created via &#x60;POST /v1/schema/custom&#x60;. Unknown / inactive schema names fall back to &#x60;native&#x60;. | [optional] |
| **format** | **String** | Statement format. | [optional][default to &#39;pdf&#39;] |

### Return type

**File**

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/pdf, text/csv, application/json


## list_transactions

> <ListTransactions200Response> list_transactions(opts)

List transactions & payments (unified ledger)

Every channel's money in one ledger: payouts that reached the host, the lines each payout paid (reservations, adjustments, resolutions, cancellation fees), reservation charges, refunds, unpaid lines and Expedia invoices — across Airbnb, Booking.com, Vrbo and Expedia. This is the one transactions read: the per-channel `/v1/channels/{airbnb,booking,vrbo,expedia}/transactions` endpoints are deprecated and return the same rows in their old shapes.  **Platform.** Each row carries a normalized `platform` — `booking` always means Booking.com however the account was connected (official API or extranet); there is no `booking_extranet`, and `?platform=booking` matches all of them. A property on the official connection only (no Extranet login) has one row per booking payout as Booking.com's Payments API reports it — `transactionId` `booking_api_<reservation number>`, `type: \"Payout\"`, `amount` the net payout, `grossAmount`, `fees.commission`, `fees.serviceFee` (payment charge), `payout.payoutId` the bank-transfer reference, status `COMPLETED` (paid) or `UPCOMING` (scheduled); cancelled bookings and bookings the guest pays at the property have no payout row. With the Extranet login connected, the Extranet payout import keeps the booking and carries the same Payments API numbers in `bookingPaymentsApi`.  **Channel fields.** Every row carries `details` with one block per channel — `airbnb`, `booking`, `vrbo`, `expedia` — and only the row's own channel is set (the others are `null`): Airbnb's host service fee, cleaning fee, guest, nights and line position; Booking.com's commission, payments service fee, statement and Payments API breakdown; Vrbo's property number, guest and bank account; Expedia's payment method and invoice balance. `account` is the connected account the row belongs to, the same block as on reservations and webhooks.  **Payouts.** A payout row's `amount` is the net the host received; the lines it paid share its `payout.payoutId` (group on it to reconcile a deposit). Airbnb and Vrbo lines sum to their payout exactly. `status`: `COMPLETED` (paid out), `RELEASED` (Airbnb released it, not paid out yet — the payout is held or accumulating) or `UPCOMING` (not released yet).  **Order and paging.** Newest first by the row's filed date (its payout's date when settled), then by channel, each payout followed by its lines. Cursor-paginated; `pagination.total` counts every row the filters match (`include_total=false` to skip it). `dataFreshness` says when each connected account's ledger was last refreshed; refresh with `POST /v1/transactions/refresh`.  Nothing about a listing that is inactive in Repull (not billed) is served — no rows, no counts, no totals: rows on inactive listings are left out; a payout whose lines are all on inactive listings is left out; a payout that also paid active listings shows only those lines, and its `amount` / `payout.paidOutAmount` are their sum, not the bank transfer. A row tied to no listing (an account-level adjustment) is served only when its account has an active listing. A payout statement that lists a booking not served is not linked (`payout.statementUnavailableReason: \"covers_inactive_listings\"`), and an Expedia property that sells an inactive listing is not served (its statements cannot be redacted). Activate the listings to see their rows.

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::TransactionsApi.new
opts = {
  platform: 'airbnb', # String | Filter to one channel: `airbnb`, `booking` (Booking.com, however connected), `vrbo` or `expedia`. Omit for all channels.
  account: 'airbnb:10000001', # String | One connected account, `provider:externalAccountId` — as in `account` on each row: `airbnb:<host id>`, `booking:<hotel id>`, `booking_extranet:<account id>`, `vrbo:<account id>`, `expedia:<property id>`. Implies its platform.
  account_id: '10000001', # String | The same as `account`. A bare id (e.g. an Airbnb host id, as `/v1/channels/airbnb/transactions` took it) needs `platform`.
  start_date: Date.parse('2013-10-20'), # Date | Inclusive lower bound on the row's filed date — its payout's date when settled, its own date otherwise. YYYY-MM-DD.
  end_date: Date.parse('2013-10-20'), # Date | Inclusive upper bound, as `start_date`.
  status: 'COMPLETED', # String | `COMPLETED`, `RELEASED` or `UPCOMING` (any case). Any other value matches the stored status exactly, as this filter did before.
  type: 'type_example', # String | Transaction type, any case — e.g. `Payout`, `Reservation`, `Adjustment`, `Resolution Payout`, `Refund`, `Invoice`.
  is_payout: true, # Boolean | When `true`, only payout rows (money that reached the host); `false` leaves them out.
  payout_id: 'payout_id_example', # String | One payout: its payout row and every line it paid.
  confirmation_code: 'confirmation_code_example', # String | Every row for one reservation — each installment, adjustment and resolution — by the channel's confirmation code.
  limit: 56, # Integer | Page size (default 100, max 500).
  cursor: 'cursor_example', # String | Opaque pagination cursor from a previous `pagination.nextCursor`.
  include_total: true # Boolean | `false` skips counting `pagination.total`. Default `true`.
}

begin
  # List transactions & payments (unified ledger)
  result = api_instance.list_transactions(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling TransactionsApi->list_transactions: #{e}"
end
```

#### Using the list_transactions_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<ListTransactions200Response>, Integer, Hash)> list_transactions_with_http_info(opts)

```ruby
begin
  # List transactions & payments (unified ledger)
  data, status_code, headers = api_instance.list_transactions_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <ListTransactions200Response>
rescue Repull::ApiError => e
  puts "Error when calling TransactionsApi->list_transactions_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **platform** | **String** | Filter to one channel: &#x60;airbnb&#x60;, &#x60;booking&#x60; (Booking.com, however connected), &#x60;vrbo&#x60; or &#x60;expedia&#x60;. Omit for all channels. | [optional] |
| **account** | **String** | One connected account, &#x60;provider:externalAccountId&#x60; — as in &#x60;account&#x60; on each row: &#x60;airbnb:&lt;host id&gt;&#x60;, &#x60;booking:&lt;hotel id&gt;&#x60;, &#x60;booking_extranet:&lt;account id&gt;&#x60;, &#x60;vrbo:&lt;account id&gt;&#x60;, &#x60;expedia:&lt;property id&gt;&#x60;. Implies its platform. | [optional] |
| **account_id** | **String** | The same as &#x60;account&#x60;. A bare id (e.g. an Airbnb host id, as &#x60;/v1/channels/airbnb/transactions&#x60; took it) needs &#x60;platform&#x60;. | [optional] |
| **start_date** | **Date** | Inclusive lower bound on the row&#39;s filed date — its payout&#39;s date when settled, its own date otherwise. YYYY-MM-DD. | [optional] |
| **end_date** | **Date** | Inclusive upper bound, as &#x60;start_date&#x60;. | [optional] |
| **status** | **String** | &#x60;COMPLETED&#x60;, &#x60;RELEASED&#x60; or &#x60;UPCOMING&#x60; (any case). Any other value matches the stored status exactly, as this filter did before. | [optional] |
| **type** | **String** | Transaction type, any case — e.g. &#x60;Payout&#x60;, &#x60;Reservation&#x60;, &#x60;Adjustment&#x60;, &#x60;Resolution Payout&#x60;, &#x60;Refund&#x60;, &#x60;Invoice&#x60;. | [optional] |
| **is_payout** | **Boolean** | When &#x60;true&#x60;, only payout rows (money that reached the host); &#x60;false&#x60; leaves them out. | [optional] |
| **payout_id** | **String** | One payout: its payout row and every line it paid. | [optional] |
| **confirmation_code** | **String** | Every row for one reservation — each installment, adjustment and resolution — by the channel&#39;s confirmation code. | [optional] |
| **limit** | **Integer** | Page size (default 100, max 500). | [optional] |
| **cursor** | **String** | Opaque pagination cursor from a previous &#x60;pagination.nextCursor&#x60;. | [optional] |
| **include_total** | **Boolean** | &#x60;false&#x60; skips counting &#x60;pagination.total&#x60;. Default &#x60;true&#x60;. | [optional][default to true] |

### Return type

[**ListTransactions200Response**](ListTransactions200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: Not defined
- **Accept**: application/json


## refresh_transactions

> <RefreshTransactions200Response> refresh_transactions(opts)

Refresh the transactions ledger from the channels

Read every connected account's transactions again from its channel — or one channel (`platform`) or one account (`account` / `account_id`) — and say per account what happened. The ledger `GET /v1/transactions` serves is kept up to date automatically (Airbnb hourly, Vrbo daily, Booking.com as payouts arrive); call this after a payout you expect has not shown up yet.  Each account reports one `status`:  - `refreshed` — read now, the ledger is current (Airbnb: its transactions API, inside this request). - `queued` — a browser read of the channel's payout pages was started and takes minutes (Vrbo, Booking.com Extranet, Expedia; Expedia returns its `jobId`). Read `GET /v1/transactions` again later; `dataFreshness` moves when it lands. - `skipped` — nothing to do, with the `reason`: `updated_by_booking` (Booking.com connectivity-API hotels: Booking.com sends payout changes as they happen), `reconnect_required` (the account's connection needs to be renewed), `listing_inactive` (an Expedia property that sells a listing inactive in Repull — its statements cannot be redacted), `no_mapped_hotels`, or `time_budget` (this request ran out of time before reaching the account — refresh it alone). - `failed` — the channel refused, with its `error` (`connection_reauth_required`, `airbnb_rate_limited`, …). One account failing never stops the others.  Body and query take the same fields; all are optional. `start_date` / `end_date` bound what is read (default: the last 12 months, and every unpaid line).

### Examples

```ruby
require 'time'
require 'repull'
# setup authorization
Repull.configure do |config|
  # Configure Bearer authorization (API Key): bearerAuth
  config.access_token = 'YOUR_BEARER_TOKEN'
end

api_instance = Repull::TransactionsApi.new
opts = {
  refresh_transactions_request: Repull::RefreshTransactionsRequest.new # RefreshTransactionsRequest | 
}

begin
  # Refresh the transactions ledger from the channels
  result = api_instance.refresh_transactions(opts)
  p result
rescue Repull::ApiError => e
  puts "Error when calling TransactionsApi->refresh_transactions: #{e}"
end
```

#### Using the refresh_transactions_with_http_info variant

This returns an Array which contains the response data, status code and headers.

> <Array(<RefreshTransactions200Response>, Integer, Hash)> refresh_transactions_with_http_info(opts)

```ruby
begin
  # Refresh the transactions ledger from the channels
  data, status_code, headers = api_instance.refresh_transactions_with_http_info(opts)
  p status_code # => 2xx
  p headers # => { ... }
  p data # => <RefreshTransactions200Response>
rescue Repull::ApiError => e
  puts "Error when calling TransactionsApi->refresh_transactions_with_http_info: #{e}"
end
```

### Parameters

| Name | Type | Description | Notes |
| ---- | ---- | ----------- | ----- |
| **refresh_transactions_request** | [**RefreshTransactionsRequest**](RefreshTransactionsRequest.md) |  | [optional] |

### Return type

[**RefreshTransactions200Response**](RefreshTransactions200Response.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

- **Content-Type**: application/json
- **Accept**: application/json

