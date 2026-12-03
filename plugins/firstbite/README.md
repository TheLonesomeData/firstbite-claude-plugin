# First Bite

First Bite is the go-to-market platform for foodservice: operator data,
prospecting and CRM in one place. This plugin connects Claude to your First
Bite account, so Claude works on the same data you see in the app:

- **Operator data and prospecting:** find commercial and non-commercial
  operators and their locations, with First Bite's filters and menu search.
- **CRM:** your accounts, contacts, deals, samples, activities and reminders,
  and reporting on your pipeline.
- **Playbooks:** step-by-step jobs written by First Bite's customer success
  team, for filing call notes, following up on a call, and creating a deal.
  A playbook is included once the connector can make every change it needs,
  so your copy may have some or none of them yet (see `skills/README.md`).

## Install

In Claude Code:

    /plugin install firstbite --marketplace TheLonesomeData/firstbite-claude-plugin

On claude.ai and in Cowork, your Claude organization's owner adds the plugin
under Organization settings > Plugins & skills. Then open the plugin's
Connectors tab and sign in to First Bite.

You need a First Bite account with assistant access. Ask your First Bite admin
or write to support@firstbite.io.

## What it connects to

The connector is First Bite's MCP server at
`https://api.firstbite.io/api/v1/mcp/`. You sign in with your First Bite login,
and Claude only sees what your account can see in the app.

Privacy policy: https://app.firstbite.io/privacy-policy
Terms of use: https://app.firstbite.io/terms-of-use

## For First Bite engineers

**Do not edit `skills/` here.** Each skill is written next to the domain it
teaches, `server/<app>/skills/<name>/SKILL.md`, because the in-app copilot and
the MCP server serve the same files (`server/common/caps/skills.py`). This
folder is the copy external hosts install, written by:

    cd server && uv run --frozen python manage.py export_capability_packs

The copy carries only the skills whose tools prod MCP registers
(`mcp_server.tools.caps_adapter.tool_names_on`), because the plugin connects to
prod: a skill that needs a write prod does not expose yet is left out until it
does, and appears on the next export with no other change. The marketplace
serves the committed copy, so regenerate it only once prod is running the
write a skill needs, not when the change that opens it merges.
`agents/manifest_test.py` fails when this copy is out of date. Check the
plugin with `claude plugin validate --strict plugins/firstbite` and the
marketplace with `claude plugin validate --strict .` from the repo root.
