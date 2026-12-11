import { defineCollection, z } from 'astro:content';
import { glob } from 'astro/loaders';

/**
 * One YAML file per product in src/content/products/.
 * Adding a product = adding one file. Nothing else to touch.
 */
const products = defineCollection({
  loader: glob({ pattern: '*.yaml', base: './src/content/products' }),
  schema: z.object({
    name: z.string().min(1),
    /** One line under the name. */
    tagline: z.string().min(1),
    /** 2–3 sentences, public-safe. */
    description: z.string().min(1),
    /** featured = own section with screenshot; compact = small card; client = client-work card. */
    tier: z.enum(['featured', 'compact', 'client']),
    /** Sort key inside its tier (ascending). */
    order: z.number().int(),
    status: z.enum(['production', 'beta', 'private', 'archived']),
    /** Short label rendered as a pill, e.g. "Beta". */
    badge: z.string().optional(),
    category: z.string().min(1),
    stack: z.array(z.string()).default([]),
    /** Public product site. Only public internet hosts. */
    url: z.string().url().optional(),
    /** Public source repository (github.com). */
    source: z.string().url().optional(),
    /** Filename inside src/assets/screens/. */
    screenshot: z.string().optional(),
    screenshotAlt: z.string().optional(),
    /** Optional caption under the screenshot (e.g. capture context). */
    screenshotNote: z.string().optional(),
    /** Set false to keep the entry out of the build (e.g. pending consent). */
    enabled: z.boolean().default(true),
    /** Rendered in the "How we build" section instead of the products list. */
    howWeBuild: z.boolean().default(false),
    /** Extra links shown after the main ones (label + url). */
    links: z.array(z.object({ label: z.string(), url: z.string().url() })).default([]),
  }),
});

export const collections = { products };
