---
name: call-notes
description: Use when a finished customer call or visit should be filed onto the right First Bite deal and company, exactly once, from a transcript, a note-taker summary, or notes the user typed or dictated; and, when the user asks, to draft the customer follow-up from it. Do not use for updating a deal's stage or value, preparing for an upcoming meeting, or questions and reports about calls.
metadata:
  packs: deals contacts
---

# First Bite Call Notes

File what was said onto the record it belongs to, without writing it twice and without inventing the record. When the user asks, also draft the customer follow-up (step 8). The sample and the stage change that follow a call belong to other playbooks.

1. Read the supplied transcript, summary, recording page, or the user's own notes. Brokers and field reps often call from a phone or visit in person, so typed or dictated notes are as good a source as a transcript: there is no recording link or note-taker id then, so leave those out. Pull out the operator, any deal the call names, the date, the participants, the recording link, and the note-taker's own id for the call if it has one. Keep the customer's wording for products and commitments; do not tidy it into ours.

   **A full transcript is logged as an activity, not pasted into a note.** When the user supplies the whole transcript and asks to log the call or meeting, and the activity tools are available, resolve the record as in steps 2 and 3, then log one Call or Meeting activity on the deal (on the company when no deal matched): the whole transcript, unchanged, as its `transcript`, and what was said, faithfully condensed, as its notes. That one write is the whole job, so skip step 4. Without the activity tools, or when the user asks for a note, file the notes in step 4.

2. Resolve the deal with `search_crm_records` (record_type `deal`) before writing anything. Obey the `match` verdict rather than your own reading of the list:
   - `exact` — one deal matched; proceed.
   - `ambiguous` — several matched. File the company note now (step 4), then show the deal candidates with their operator, product, stage and owner, and ask which one also gets it. Do not pick the first, the most recent, or the one whose name looks closest.
   - `none`, or only closed deals — file the note on the company alone, and say that no open deal matched. Never create or reopen a deal so that a note has somewhere to go; offer it instead.

3. Do not resolve the deal with reporting or current-view tools. They read the projection behind the deals table, which lags the live records and does not move at all on some environments, so a deal created recently will read as missing. `search_crm_records` (record_type `deal`) reads what you can actually write to.

4. Write the note with `manage_crm_records` (record_type `note`, action `create`), once on the deal (`target: "deal"`) and once on its company (`target: "company"`, `target_id` = the deal's `contact_company_id`). If the call was about one store rather than the account, use `target: "location"` with the door's id instead of the company. Once the deal is `exact`, propose both straight away: their approval is where the user confirms, so never ask first in text.
   - `content` is **plain text** and must be words from the call or the user, never a summary you wrote to fill a gap. Never send HTML, Markdown tables, or `<br>`; it is escaped for you and markup will be shown to the user literally.
   - Always pass `source.system`, naming the note-taker in plain lowercase (`fathom`, `gong`). For the user's own typed or dictated notes, the system is the assistant you are running in (`claude`, `chatgpt`), with no `external_id`.
   - Pass `source.external_id` whenever the upstream call has an id. This is what makes a re-import safe: with it, the same call filed again returns the existing note even if the summary was regenerated with different wording. Without it, only a byte-identical re-import is caught.
   - Pass `source.url` for the recording link so a reader can get back to the call.
   - A note holds the summary, never the whole transcript.
   - If the user points at a summary you do not have ("file that summary"), ask for it. Do not compose one.

5. Read `created_now` in the response and report it honestly. `created_now: false` means the note was already there and nothing was written; say that, rather than telling the user you added a note. A re-run that writes nothing is the tool working, not a failure.

6. Confirm with `get_crm_records` (record_type `deal`) if the user needs assurance the note landed. Do not assert success purely from the write's own response.

7. Say plainly what you could not do. When the call names a next step, offer a reminder for it by its date; never set one unasked. If no capability exists for the deal's stage or for a follow-up reminder, name the gap. Do not approximate a missing capability with one that happens to be available: a note is not a stage change.

8. **Draft the follow-up, when the user asks for one.** Write it from what was said: the confirmed commitments, the answers the customer is waiting for, and the next step with its date. Ask only for details that are genuinely missing. Never claim a sample was requested, shipped or delivered unless First Bite says so. When the call names someone who is not yet a contact, look them up with `search_crm_records` (record_type `contact`) and `get_crm_records` (record_type `contact`) before offering `manage_crm_records` (record_type `contact`, action `create`), or `manage_crm_records` (record_type `contact`, action `update`) for a changed title or email. The follow-up stays a draft, even when the user says "send it today": nothing here sends email.

9. Report what is now in First Bite, what is a draft for the user to review, and what could not be done because a tool or a fact was missing.

Nothing in this playbook sends anything to a customer.
