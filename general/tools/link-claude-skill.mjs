// Links every skill in .agents/skills into .claude/skills, where Claude Code looks for them:
// a directory junction on Windows (no admin rights needed), a relative symlink elsewhere.
// Safe to repeat: working links are kept, and any other existing path is never replaced.
//
// Usage: node tools/link-claude-skill.mjs
import { existsSync, lstatSync, mkdirSync, readdirSync, realpathSync, symlinkSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

function linkClaudeSkills(root) {
    const sourceDir = join(root, '.agents', 'skills');
    const linkDir = join(root, '.claude', 'skills');
    const skills = existsSync(sourceDir)
        ? readdirSync(sourceDir, { withFileTypes: true }).filter(e => e.isDirectory()).map(e => e.name)
        : [];
    if (skills.length === 0) {
        console.log('No skills in .agents/skills, nothing to link.');
        return;
    }

    // Check the whole set before creating any link.
    const pending = [];
    for (const skill of skills) {
        const source = join(sourceDir, skill);
        const link = join(linkDir, skill);
        if (!existsSync(join(source, 'SKILL.md'))) {
            throw new Error(`missing SKILL.md in ${source}`);
        }
        if (!isPresent(link)) {
            pending.push({ skill, source, link });
        } else if (existsSync(link) && realpathSync.native(link) === realpathSync.native(source)) {
            console.log(`  = ${skill} (linked)`);
        } else {
            throw new Error(`refusing to replace ${link}, expected a link to ${source}`);
        }
    }

    mkdirSync(linkDir, { recursive: true });
    for (const { skill, source, link } of pending) {
        if (process.platform === 'win32') {
            symlinkSync(source, link, 'junction');
        } else {
            symlinkSync(relative(linkDir, source), link, 'dir');
        }
        console.log(`  + ${skill}`);
    }
}

// Unlike existsSync, also true for a link whose target is gone.
function isPresent(path) {
    try {
        lstatSync(path);
        return true;
    } catch (error) {
        if (error.code === 'ENOENT') { return false; }
        throw error;
    }
}

try {
    linkClaudeSkills(resolve(dirname(fileURLToPath(import.meta.url)), '..'));
} catch (error) {
    console.error(`link-claude-skill: ${error.message}`);
    process.exitCode = 1;
}
