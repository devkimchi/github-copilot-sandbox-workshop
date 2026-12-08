import { defineCollection } from 'astro:content';
import { glob } from 'astro/loaders';
import { DOCS, idForSource } from './site-config.mjs';

// 저장소 루트의 원본 Markdown을 그대로 읽는다. 복사본이나 생성 파일을 만들지 않는다.
const docs = defineCollection({
  loader: glob({
    base: '..',
    pattern: DOCS.map((doc) => doc.source),
    generateId: ({ entry }) => idForSource(entry),
  }),
});

export const collections = { docs };
