import { createClient } from '@supabase/supabase-js';
import type { Database } from './types';

// Adresse et clé publique : voir le fichier .env
const SUPABASE_URL = import.meta.env.VITE_SUPABASE_URL;
const SUPABASE_PUBLISHABLE_KEY = import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY;

// Ce site a son propre espace « offo » dans une base partagée
export const supabase = createClient<Database, "offo">(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, {
  db: { schema: "offo" },
  auth: {
    storage: localStorage,
    persistSession: true,
    autoRefreshToken: true,
  },
});
