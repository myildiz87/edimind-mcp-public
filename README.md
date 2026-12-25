# edimind-mcp: EDI tools for AI assistants

[![npm](https://img.shields.io/npm/v/edimind-mcp)](https://www.npmjs.com/package/edimind-mcp)
[![MCP Registry](https://img.shields.io/badge/MCP%20Registry-io.github.myildiz87%2Fedimind--mcp-blue)](https://registry.modelcontextprotocol.io/v0/servers?search=edimind)

**edimind-mcp** is an [MCP](https://modelcontextprotocol.io) server that lets AI assistants (Claude, Cursor,
VS Code, and others) work with EDI messages. Ask your assistant in plain language and it will:

- **parse** a VDA or EDIFACT message into structured JSON,
- **validate** it against the generic rules of the standard,
- **explain errors in plain language** (English, Turkish, German): what is wrong, the likely cause, how to fix it,
- **generate test messages**, valid or with deliberately injected errors,
- **look up** records, fields, segments and code values.

It runs **locally** on your computer. No message content is sent anywhere, and no AI model is called inside the tool.

> This repository holds documentation and the issue tracker. The package itself is published on
> [npm](https://www.npmjs.com/package/edimind-mcp); its source code is not public.

**Need SAP IDoc mappings or IDoc status help?** See the paid companion tool, [EDI Reference MCP on Apify](https://apify.com/myildiz87/edi-reference-mcp).

## Supported standards

| Family | Messages | Status |
| --- | --- | --- |
| VDA (German automotive, fixed 128-character records) | 4905 delivery schedule, 4913 delivery note and transport data | Parse, validate, explain, generate |
| UN/EDIFACT D.96A | ORDERS, DESADV, DELFOR, INVOIC, CONTRL | Parse, validate (segment order, mandatory segments and groups, repeats, qualifier codes, GLN/GTIN check digits, dates), explain, generate |
| UN/EDIFACT, other directories | any | Envelope and syntax checks |
| ANSI X12 | recognised | Planned |

Only generic rules of the standards are applied. There are no partner- or company-specific rules.

## Tools

| Tool | What it does |
| --- | --- |
| `edi_parse` | Raw message to structured JSON, with VDA fields and EDIFACT segments named |
| `edi_validate` | Checks against the standard's rules; returns errors and warnings with exact positions |
| `edi_explain` | Plain-language what / likely cause / fix for a message, an issue code, or a partner's CONTRL rejection |
| `edi_generate_test` | Valid or deliberately broken test messages with invented data, plus the list of injected errors |
| `edi_lookup` | Reference, for example `VDA 4913 714`, `EDIFACT DTM`, `DTM 137`, `ORDERS` |

All tools are read-only.

### Example prompts

- "Validate this VDA 4913 file and explain every error in German."
- "Why did my partner's CONTRL reject this DESADV?"
- "Generate a VDA 4905 delivery schedule with a wrong trailer count so I can test my import."
- "Convert this EDIFACT ORDERS message to JSON."
- "What is field 7 of VDA 4913 record 714?"

### Output

Every tool returns the same stable JSON envelope (`schemaVersion` 1.0), so it can also be used by scripts and other
AI agents:

```json
{
  "schemaVersion": "1.0",
  "tool": "edi_validate",
  "standard": { "family": "VDA", "message": "4913", "version": "03" },
  "valid": false,
  "reviewRequired": true,
  "issues": [
    {
      "code": "VDA_TRAILER_COUNT_MISMATCH",
      "severity": "error",
      "explanation": {
        "lang": "en",
        "what": "The trailer says there are 1 records of type 714, but the file contains 2.",
        "likelyCause": "A record was added or removed after the trailer was calculated.",
        "fix": "Set Number of 714 records in the trailer to 0000002, or restore the missing/extra record."
      },
      "location": { "line": 8, "record": "719", "field": 6, "position": [27, 33] }
    }
  ]
}
```

## Install

Requires [Node.js](https://nodejs.org) 20 or newer.

### Claude Desktop

Open Settings, then Developer (or Extensions > Local MCP servers) > Edit config, and add this to
`claude_desktop_config.json` (keep any servers you already have):

```json
{
  "mcpServers": {
    "edimind": {
      "command": "npx",
      "args": ["-y", "edimind-mcp"]
    }
  }
}
```

Restart Claude Desktop. On Windows, if `npx` is not found, use `"command": "npx.cmd"`, or install once with
`npm install -g edimind-mcp` and use `"command": "edimind-mcp"` with no args.

### Claude Code

```bash
claude mcp add edimind -- npx -y edimind-mcp
```

### Cursor, VS Code and other MCP clients

Add a stdio server with command `npx` and arguments `-y edimind-mcp`.

## Free and paid

This npm package is **free to use**, also commercially. It contains parsing, structure and field validation,
plain-language explanations, test message generation and lookups.

Deeper content checks (for example package and quantity consistency in VDA 4913, call-off code rules in VDA 4905,
amount and VAT reconciliation in INVOIC), bulk validation and mapping suggestions are planned as a separate paid
service. The free result says so with `contentChecked: false`. The EDI Reference MCP below is a different tool: it
answers reference questions and does not check messages.

## Companion tool: EDI Reference MCP (paid, SAP IDoc mapping)

Working with SAP? **[EDI Reference MCP on Apify](https://apify.com/myildiz87/edi-reference-mcp)** is a separate hosted MCP server by the
same author. It goes further than the free `edi_lookup` tool:

| Question | Example |
| --- | --- |
| Where does an EDIFACT field go in SAP? | `LOC 11` of a DELFOR: IDoc field `E1EDP10-DFABL` |
| Why is my IDoc stuck? | Status 51: meaning, typical causes, which transactions to check |
| What does a code or segment mean, and how is a message built? | Full D.96A code lists, segments and message structures |

Pay per answer: $0.005 for an EDIFACT lookup, $0.02 for an SAP answer; failed calls are free. It needs an Apify
account and accepts short identifiers only (codes, segment tags, message types, status numbers), never whole messages.
SAP answers describe typical practice; check them in your own system.

## Privacy

- edimind-mcp runs only on your computer. It makes no network connections, has no telemetry, and does not save
  message content.
- When you paste a message into an AI assistant, the assistant's provider receives that text under its own terms.
  Mask sensitive data (prices, addresses, partner IDs, names) first if your agreements require it.
- **Do not paste real production messages into public GitHub issues.** Use invented or anonymised values, or send
  files by email.

## Disclaimer and trademarks

Results are aids for developers. They do not replace the checks agreed with your trading partners or their
implementation guides; always test with your partner before going live.

VDA, EDIFACT, X12, SAP, GS1 and other names are trademarks of their respective owners and are used only to describe
compatibility. edimind-mcp is an independent project and is not affiliated with, endorsed by or sponsored by any of
them.

## License

Copyright (c) 2026 Mustafa YILDIZ. Free to use, proprietary: see [LICENSE](LICENSE).

## Contact and support

- Questions, bugs and feature requests: [open an issue](https://github.com/myildiz87/edimind-mcp-public/issues)
- Email: [yildizz.mustafa@gmail.com](mailto:yildizz.mustafa@gmail.com)
