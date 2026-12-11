---
name: sample-follow-up
description: Use when samples have gone out and the user wants to know which operators to check in with, or wants the check-in emails drafted ("who should I follow up with on samples?", "draft follow-ups for last week's samples"). Finds the samples that have had time to land and that nobody has followed up on, drafts one check-in per company, and offers a reminder. Never sends anything. Do not use for requesting, approving or cancelling a sample.
metadata:
  packs: samples contacts deals activities reminders reporting
---

# Follow up on samples

A sample only turns into a deal when someone follows up after it lands, and that is the step reps drop most often. This playbook finds the samples that are due a check-in, leaves alone the customers someone has already talked to, and drafts the check-ins for the user to send.

## 1. Ask for the user's timing first

Teams time this differently, so ask before you look, in one short message. Offer the same defaults the Samples agent in the Action Center uses, so the answer can be "the defaults":

- **Check it arrived:** 1 day after the sample lands, or skip this step.
- **Ask for feedback:** 7 days after it lands. Other common choices are 3 days, 5 days or 2 weeks.
- **Count from:** the delivery date (the default), the shipping date, or the date it was requested.
- **Leave out** samples more than 45 days past that date: they are history, not a follow-up.

If the user already said when ("samples that landed last week", "use the defaults"), use that and do not ask again. Say which settings you used in your answer.

## 2. Find the samples

- List the user's samples with `search_crm_records` (record_type `sample`), their own requests only, in the statuses submitted, accepted, sent and delivered. Never follow up on a sample that is pending review, rejected or cancelled. A manager who asks about the team's samples gets everyone's; say that is what you did.
- When counting from delivery, narrow the list to the delivery window you need. Read a sample in full with `get_crm_records` (record_type `sample`) when you need its products, recipient or dates.

## 3. Work out each sample's date

- **From delivery:** the delivery date. Not every team uses sample tracking. When a sample has tracking on and is not marked delivered yet, it is not due: leave it out. When it has no tracking, or is marked delivered with no delivery date, use the date it was needed by, then the date it was requested, and say which one you used.
- **From shipping:** the shipped date, with the same fallback.
- **From the request:** the date it was requested.

A sample is due when that date plus the wait has passed and the date is no older than the cut-off. When both steps are on, the arrival check is due first; the feedback step follows once its own wait has passed.

## 4. Leave alone customers someone already talked to

Work one company at a time: several samples to one operator get one check-in. Skip a company when, on or after the sample's date, any of these happened:

- a note on the company or its deals, when your tools can read notes,
- a completed call, meeting or visit (`search_crm_records` (record_type `activity`) on the company, completed only),
- a reminder created on the company or its deals (`search_crm_records` (record_type `reminder`)),
- an email to or from the customer: read the deals on that company with `run_report_query` (the deals source, filtered to the company) and use the days since the last email sent and the last email received. Check field names with `get_source_fields` rather than guessing them.

A company with no deal has no email history to read that way: say you could not check its email. List the companies you skipped, with the reason, in one line each.

## 5. Draft the check-ins

One draft per company, addressed to the sample's recipient (`get_crm_records` (record_type `contact`) when it names a contact). Keep it short and in the user's voice:

- **Arrival check:** "Just checking that your samples arrived in good shape. Let me know if anything was missing or damaged in transit."
- **Feedback:** "Have you had a chance to try the samples? I would love to hear what you and the team thought, and I am happy to set up a tasting or a quick call to talk through next steps."

Name the products the way the sample lists them. For feedback, ask whether the kitchen has run it in service and, when they liked it, which distributor they would order through: that is what turns a good tasting into a first order. A chain's headquarters is a decision for the whole system, so ask who else needs to taste it before it goes on the menu.

These are drafts. Nothing in this playbook sends email, and you never claim a sample shipped or arrived unless First Bite says so.

## 6. Offer the next step

- **A reminder** for the next touch (the feedback step after an arrival check, or a second nudge a week after feedback was asked for): offer it, and create it with `manage_crm_records` (record_type `reminder`, action `create`) when the user says yes.
- **The deal's stage:** when a sample is linked to a deal that is still in an early stage, offer to move it to the workspace's sampling stage. Read the real stages with `describe_crm_records` (record_type `deal`) and move it with `manage_crm_records` (record_type `deal`, action `update`) only when the user agrees. Never move a stage unasked.

## Report back

A short table, one row per company: the operator, the products, why it is due ("Delivered Oct 14", "Requested delivery was Oct 14, no tracking on this sample", "Requested Oct 7, 7 days ago"), which step, and the draft. Then the companies you skipped and why, and any reminder or stage change you made.
