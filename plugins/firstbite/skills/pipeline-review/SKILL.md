---
name: pipeline-review
description: Use when a rep or manager wants to review the pipeline (weekly, monthly or ad hoc) or asks which deals have gone quiet or stuck ("pipeline review", "which deals are stale?", "did my reps work their deals this week?"). Totals the open pipeline the way the user groups it, lists the quiet and stuck deals, and offers reminders, stage moves and a saved report. Do not use for creating deals or filing call notes.
metadata:
  packs: deals reporting reminders
---

# Review the pipeline

A pipeline review answers two questions: what is in the pipeline, and which deals nobody is working. Every business draws those lines differently, so ask, then answer from the report engine rather than by reading deals one page at a time.

## 1. Ask what the user counts as stale

Before you look, ask in one short message, offering the defaults the Deal Updates agent in the Action Center uses, so the answer can be "the defaults":

- **Quiet:** no conversation with the customer for 7 days, on the deal or on its company.
- **Stuck:** 14 days or more in the same stage.
- **Too old to count:** deals with nothing at all for 90 days or more are left out of the list and counted separately.
- **Grouped by:** rep, stage, product, distributor or broker, the customer's segment, or a deal tag; whatever the business runs its review by. Ask; do not assume.
- **Whose deals:** the user's own, or the whole team's.

If the user already said ("my deals, by stage, use the defaults"), do not ask again. Say which settings you used in your answer.

## 2. Read the pipeline's shape

- Read the stages with `describe_crm_records` (record_type `deal`): their names, their win rates (how far along each one is) and which ones close a deal.
- Read the deals source's fields with `get_source_fields` before writing a query. Use the field names it lists, never guessed ones, and group by the field that matches the user's choice.

## 3. Total the open pipeline

Run one grouped query with `run_report_query` on the deals source: open deals only, grouped the way the user chose, counting deals and summing expected revenue and volume. Never total or count deals by paging through `search_crm_records` (record_type `deal`); a page is not the whole pipeline. Report volume in the account's own unit alongside revenue: foodservice teams often plan in cases or pounds.

## 4. Find the quiet and the stuck deals

Run two list queries on the deals source, open deals only, and merge them by deal:

- **Quiet:** days since the latest activity on the deal **and** days since the latest activity on its company both at or over the user's number. Reps log calls and email against the company, not the deal, so a deal is only quiet when its company is quiet too.
- **Stuck:** days in the current stage at or over the user's number.

A company nobody has ever worked has no number for its latest activity, and a numeric filter drops it: find those with an is-empty filter and count them as quiet. Filter on outcome by the option value the field lists (open, not Open).

Show for each: the deal, the operator, the owner, the stage, days in stage, days since the latest activity, whether a follow-up is scheduled, and its expected revenue. Sort the biggest first. Leave out the deals past the "too old" line, and say how many there are; offer to list them so the user can close them out.

Closed won is not the finish line in foodservice: a won deal still has to turn into orders through the distributor. If the user asks, list won deals with no activity since they closed the same way.

## 5. Offer the fixes

- **A reminder** on each quiet deal with no follow-up scheduled: offer them in one list and create the ones the user picks with `manage_crm_records` (record_type `reminder`, action `create`).
- **Stage moves** the user decides on: `manage_crm_records` (record_type `deal`, action `update`). Never move or close a deal unasked, and close a deal as lost only when the user says so. A stage that asks for a form follows the create-deal playbook's steps.
- **A saved report**, so the review can be run again from First Bite: `manage_reports` (record_type `saved_report`, action `save`) with the queries you ran, named for the review ("Weekly pipeline review"). First Bite does not run it on a schedule; the user's assistant can, if it schedules tasks.

## Report back

Lead with the totals table, then the quiet and stuck deals, then what you changed (reminders, stage moves, the saved report) and what you left for the user. Keep it to what the user can act on this week.
