import { defineCollection } from 'astro:content';
import { glob } from 'astro/loaders';
import { z } from 'astro/zod';

// Une proposition = un fichier Markdown dans src/content/propositions/.
const propositions = defineCollection({
  loader: glob({ pattern: '**/*.md', base: './src/content/propositions' }),
  schema: z.object({
    titre: z.string(),
    theme: z.enum([
      'Économie',
      'Travail',
      'Santé',
      'Éducation',
      'Écologie',
      'Sécurité',
      'Justice',
      'Institutions',
      'Europe et international',
      'Logement',
      'Culture',
      'Numérique',
    ]),
    resume: z.string().max(280),
    ordre: z.number().int().default(100),
    // Sources vérifiables qui appuient la proposition (titre + URL).
    sources: z
      .array(z.object({ titre: z.string(), url: z.url() }))
      .default([]),
    brouillon: z.boolean().default(false),
  }),
});

export const collections = { propositions };
