import { supabase } from "@/integrations/supabase/client";

/** Réponse simple tirée des textes de la table knowledge_base (sans intelligence artificielle, donc sans frais). */

const SANS_REPONSE =
  "Je n'ai pas cette information. Écrivez-nous avec le formulaire ou sur WhatsApp au +225 07 57 70 59 86.";

const nettoyer = (t: string) =>
  t.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^a-z0-9]+/g, " ").trim();

// "horaires" et "horaire", "contacter" et "contactez" doivent se reconnaître
const proches = (a: string, b: string) => {
  const n = Math.min(a.length, b.length);
  return n < 5 ? a.replace(/s$/, "") === b.replace(/s$/, "") : a.slice(0, Math.max(5, n - 2)) === b.slice(0, Math.max(5, n - 2));
};

type Texte = { titre: string; mots: string[]; contenu: string };
let textes: Texte[] | null = null;

const charger = async () => {
  if (textes) return textes;
  const { data, error } = await supabase.from("knowledge_base").select("content, metadata");
  if (error) throw error;
  textes = (data ?? []).map((d) => {
    const m = (d.metadata ?? {}) as { title?: string; tags?: string };
    return { titre: nettoyer(m.title ?? ""), mots: nettoyer(m.tags ?? "").split(" "), contenu: d.content };
  });
  return textes;
};

export const repondre = async (question: string): Promise<string> => {
  const liste = await charger();
  const q = nettoyer(question);
  const mots = [...new Set(q.split(" "))].filter((m) => m.length > 2);

  if (/^(bonjour|bonsoir|salut|shalom|coucou|hello)\b/.test(q) && mots.length <= 2) {
    return "Bonjour 👋 Demandez-moi nos services, nos délais, nos formations ou comment nous joindre.";
  }
  if (/\bmerci\b/.test(q) && mots.length <= 3) return "Avec plaisir ! À bientôt.";

  const notes = liste
    .map((t) => ({
      t,
      note: mots.reduce(
        (n, m) => n + (t.mots.some((x) => proches(x, m)) ? 2 : 0) + (t.titre.split(" ").some((x) => proches(x, m)) ? 1 : 0),
        0,
      ),
    }))
    .filter((x) => x.note >= 2)
    .sort((a, b) => b.note - a.note);

  return notes[0]?.t.contenu ?? SANS_REPONSE;
};
