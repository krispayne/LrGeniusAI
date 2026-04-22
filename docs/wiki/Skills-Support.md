# Skills Support

LrGeniusAI now supports **Agent Skills** - a standardized format for extending AI capabilities with specialized knowledge and workflows.

## What are Skills?

Skills are plain-text markdown files stored in a platform-specific directory that provide specialized prompts for specific tasks. When you select a skill in the **Analyze & Index** dialog, the AI will use that skill's specialized instructions to generate more targeted metadata.

## Skill Directory Paths

| Platform | Path |
|----------|------|
| **macOS** | `~/.agents/skills/` |
| **Windows** | `C:\Users\YourUsername\AppData\Local\LrGeniusAI\.agents\skills\` |

> **Note:** On Windows, the `AppData` folder is hidden by default. You can access it by typing `%LOCALAPPDATA%\LrGeniusAI\.agents\skills\` in the File Explorer address bar.

## Creating Skills

### File Format

Each skill is a `.md` file with YAML frontmatter followed by the skill instructions:

```markdown
---
name: portrait-analysis
description: Specialized prompt for analyzing portrait photos with people and faces
compatibility: Designed for LrGeniusAI
scope: metadata
priority: 10
---

You are a professional portrait photographer with expertise in...
```

### Frontmatter Fields

| Field | Required | Description |
|-------|----------|-------------|
| `name` | Yes | Skill identifier (lowercase, numbers, hyphens only). Max 64 characters. |
| `description` | Yes | What the skill does and when to use it. Max 1024 characters. |
| `scope` | No | `metadata` (default) or `all`. Determines where skill appears. |
| `priority` | No | Numeric value for sorting (higher = first in list). |
| `compatibility` | No | Environment requirements (e.g., "Designed for LrGeniusAI"). Filters which skills are exposed. |

### Example Skills

**Portrait Analysis Skill** (`portrait-analysis.md`):
```markdown
---
name: portrait-analysis
description: Specialized prompt for analyzing portrait photos with people and faces
scope: metadata
priority: 10
---

You are a professional portrait photographer with expertise in:
- Identifying facial features and expressions
- Assessing lighting quality and direction
- Evaluating composition and framing
- Noting clothing and styling details
```

**Landscape Analysis Skill** (`landscape-analysis.md`):
```markdown
---
name: landscape-analysis
description: Specialized prompt for analyzing landscape and nature photos
scope: metadata
priority: 8
---

You are a professional landscape photographer with expertise in:
- Identifying geographic features and terrain
- Assessing natural lighting conditions
- Evaluating composition and perspective
- Noting flora and fauna details
```

## Using Skills

### Selecting a Skill

1. Open **Analyze & Index Photos...** from the LrGeniusAI menu
2. Go to the **Metadata Options** tab
3. In the **Skill** section, select a skill from the dropdown
4. The skill description will appear below the selector
5. Click **Refresh Skill List** to reload skills from disk

### Skill Directory

Skills are stored in:

- **macOS:** `~/.agents/skills/`
- **Windows:** `%LOCALAPPDATA%\LrGeniusAI\.agents\skills\`

You can:
- Create new `.md` files in this directory
- Organize skills into subdirectories (for future enhancement)
- Edit existing skills in your favorite text editor
- Delete skills to remove them from the list

### Refreshing Skills

Click the **Refresh Skill List** button to:
- Reload all skills from disk
- See newly created skills
- Update modified skills
- Remove deleted skills

## Troubleshooting

### "No skills found"

- Ensure the skills directory exists at the correct platform-specific path
- Check that skill files have valid YAML frontmatter
- Verify skill names follow naming conventions (lowercase, numbers, hyphens)

### "Error loading skills: ..."

- Check file permissions on the skills directory
- Verify YAML syntax in skill files
- Look for invalid characters in skill names

### Skills not appearing in dropdown

- Ensure `scope: metadata` or `scope: all` is set in frontmatter
- Check that `name` field is present and valid
- Click **Refresh Skill List** button

### Invalid skill name format

Skill names must:
- Be 1-64 characters
- Contain only lowercase letters, numbers, and hyphens
- Not start or end with a hyphen
- Not contain consecutive hyphens

**Valid:** `portrait-analysis`, `landscape-tips`, `a1`
**Invalid:** `Portrait-Analysis`, `-starts-with-hyphen`, `double--hyphen`

## Best Practices

1. **Keep descriptions concise** - Include keywords that help the AI identify when to use the skill
2. **Use meaningful names** - Choose descriptive, lowercase names with hyphens
3. **Set appropriate priority** - Higher priority skills appear first in the list
4. **Use compatibility field** - Declare environment requirements to filter relevant skills
5. **Test your skills** - Run a few photos with each skill to verify effectiveness
6. **Document your skills** - Add comments or reference files explaining the skill's purpose

## Compatibility-Based Filtering

Skills can declare their intended environment using the `compatibility` field in the YAML frontmatter. This allows LrGeniusAI to expose only relevant skills based on the target environment.

### How It Works

When LrGeniusAI loads skills, it filters them by checking if the skill's `compatibility` field contains the string "LrGeniusAI". Skills without a `compatibility` field are considered compatible with all environments.

### Examples

**Skill for LrGeniusAI:**
```markdown
---
name: portrait-analysis
description: Specialized prompt for analyzing portrait photos
compatibility: Designed for LrGeniusAI
scope: metadata
priority: 10
---
```

**Skill for Other Tools:**
```markdown
---
name: pdf-processing
description: Extract PDF text and fill forms
compatibility: Requires Python 3.14+ and access to the internet
scope: metadata
priority: 8
---
```

**Universal Skill (No Compatibility Field):**
```markdown
---
name: general-tips
description: General photography tips
scope: metadata
priority: 5
---
```

### Implementation Details

- Skills with `compatibility: Designed for LrGeniusAI` are exposed in the LrGeniusAI skill selector
- Skills with other compatibility values (e.g., "Requires Python 3.14+") are filtered out
- Skills without a `compatibility` field are included by default
- The filtering is case-insensitive

## Future Enhancements

Potential future features:
- Advanced compatibility matching (e.g., version requirements)
- Skill variables and placeholders
- Built-in skill templates
- In-plugin skill editor
- Skill dependencies

## Learn More

- [Agent Skills Specification](https://agentskills.io/specification)
- [Agent Skills Quickstart](https://agentskills.io/skill-creation/quickstart)
- [Agent Skills GitHub](https://github.com/agentskills/agentskills)
