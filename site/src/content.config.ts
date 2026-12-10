import { defineCollection } from 'astro:content';
import { glob } from 'astro/loaders';
import { PAGES, idForSource } from './site-config.mjs';

// Reads the published Markdown in place: the source language from the repository root and
// reviewed translations from localizations/<code>/. Creates no copies or generated files.
const docs = defineCollection({
  loader: glob({
    base: '..',
    pattern: PAGES.map((page) => page.source),
    generateId: ({ entry }) => idForSource(entry),
  }),
});

export const collections = { docs };
