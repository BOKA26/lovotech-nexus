-- Base complète de ce site : son espace réservé dans un projet Supabase partagé.
-- Administrateurs : un seul endroit, invisible du public
create schema prive;
create table prive.admins (user_id uuid not null references auth.users(id) on delete cascade, site text not null, primary key (user_id, site));
alter table prive.admins enable row level security;
create function prive.est_admin(_site text) returns boolean language sql stable security definer set search_path = ''
as $$ select exists (select 1 from prive.admins where user_id = (select auth.uid()) and site in (_site, '*')) $$;
revoke all on function prive.est_admin(text) from public;
grant usage on schema prive to authenticated;
grant execute on function prive.est_admin(text) to authenticated;

-- ===== offo =====
create schema offo;
grant usage on schema offo to anon, authenticated, service_role;
create table offo.knowledge_base (id uuid primary key default gen_random_uuid(), content text not null, metadata jsonb default '{}'::jsonb, created_at timestamptz default now());
alter table offo.knowledge_base enable row level security;
grant select on offo.knowledge_base to anon, authenticated;
create policy "lecture publique" on offo.knowledge_base for select using (true);
create table offo.contact_submissions (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 200),
  email text not null check (char_length(email) between 3 and 320),
  phone text check (char_length(phone) <= 50),
  project_type text check (char_length(project_type) <= 200),
  message text not null check (char_length(message) between 1 and 5000),
  created_at timestamptz not null default now());
create table offo.projects (
  id uuid primary key default gen_random_uuid(),
  title text not null, description text not null, image text not null,
  tags text[] not null default '{}', link text not null,
  created_at timestamptz not null default now());
alter table offo.contact_submissions enable row level security;
alter table offo.projects enable row level security;
grant insert on offo.contact_submissions to anon, authenticated;
grant select, delete on offo.contact_submissions to authenticated;
grant select on offo.projects to anon, authenticated;
grant insert, update, delete on offo.projects to authenticated;
create policy "ecrire" on offo.contact_submissions for insert to anon, authenticated with check (true);
create policy "admin lit" on offo.contact_submissions for select to authenticated using (prive.est_admin('offo'));
create policy "admin supprime" on offo.contact_submissions for delete to authenticated using (prive.est_admin('offo'));
create policy "lecture publique" on offo.projects for select using (true);
create policy "admin gere" on offo.projects for all to authenticated using (prive.est_admin('offo')) with check (prive.est_admin('offo'));
insert into offo.projects (title, description, image, tags, link) values
('Officina Djeneka', 'Le site complet d''un garage : services, devis, location et espace client.', 'https://djeneka-n3.vercel.app/apercu.jpg', array['Web','Business'], 'https://djeneka-n3.vercel.app'),
('La Chambre Haute', 'Le site d''une église de Bingerville : horaires, vidéos, contact et assistant.', 'https://chambre-haute-bingerville.vercel.app/apercu.jpg', array['Web','ONG & Social'], 'https://chambre-haute-bingerville.vercel.app'),
('MEVOS', 'Le site d''une église évangélique : prière, visites, missions et assistant.', 'https://mevos.vercel.app/apercu.jpg', array['Web','ONG & Social'], 'https://mevos.vercel.app');
insert into offo.knowledge_base (content, metadata) values
('Offotechword aide les entreprises, startups et indépendants à utiliser l''intelligence artificielle pour automatiser leur travail, sans écrire de code.', '{"title":"Présentation","tags":"offotechword,presentation,entreprise,mission,connaitre"}'::jsonb),
('Nos services : intégration d''outils IA, chatbots intelligents, automatisation de processus et formation à l''IA sans code.', '{"title":"Services","tags":"service,services,offre,proposez,faites,outil,integration"}'::jsonb),
('Nous créons des chatbots qui répondent 24h/24 sur votre site, WhatsApp ou Telegram. Comptez 1 à 2 semaines.', '{"title":"Chatbots","tags":"chatbot,robot,assistant,whatsapp,telegram,client"}'::jsonb),
('Nous automatisons les tâches répétitives (marketing, comptabilité, administration) avec des outils comme n8n et Supabase.', '{"title":"Automatisation","tags":"automatisation,automatiser,processus,n8n,comptabilite,marketing"}'::jsonb),
('Nous proposons des ateliers pratiques d''IA sans code pour les particuliers, les entreprises et les enseignants. Laissez vos coordonnées dans le formulaire.', '{"title":"Formation","tags":"formation,former,apprendre,cours,atelier,enseignant"}'::jsonb),
('Délais habituels : page de présentation 2 à 5 jours, chatbot 1 à 2 semaines, application complète 3 à 6 semaines.', '{"title":"Délais","tags":"delai,temps,duree,semaine,combien,quand"}'::jsonb),
('Le prix dépend du projet. Décrivez votre besoin dans le formulaire (type de projet, objectif, délai) : l''audit de départ est gratuit.', '{"title":"Prix et audit","tags":"prix,tarif,cout,coute,budget,devis,audit,gratuit"}'::jsonb),
('Téléphone et WhatsApp : +225 07 57 70 59 86. Ou écrivez-nous avec le formulaire du site.', '{"title":"Contact","tags":"contact,contacter,telephone,numero,appeler,joindre,parler,mail,email"}'::jsonb),
('Nous sommes à Abidjan. Horaires : lundi à vendredi 8h–18h, samedi 9h–13h.', '{"title":"Horaires et adresse","tags":"horaire,heure,ouvert,adresse,lieu,situe,trouve,abidjan"}'::jsonb);
