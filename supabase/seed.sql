-- Lia · demo data, taken from the prototype (docs/lia-prototype.html).
-- Loaded by `./lia db-reset` on the LOCAL database only. Every row has
-- is_demo = true: `select public.delete_demo_data();` removes them all.
--
-- Demo accounts (local only, no password: sign in with the e-mail code, read
-- in Mailpit at http://localhost:54324):
--   admin@lia.test     Lia team (admin)
--   colombes@lia.test  manager of Orphelinat Les Colombes
--   ayaba@lia.test     donor living in France
--   rodrigue@lia.test  donor living in Benin
--   sena@lia.test      donor living in Benin
--   herve@lia.test     donor living in France
-- Invitation code of "Les Petites Mains" (managed by Lia): 246810.
--
-- Dates are relative to the day of the reset, so the demo always looks current.

-- Act as the server, so the status triggers accept the demo history.
select set_config('request.jwt.claims', '{"role": "service_role"}', false);

-- ---------------------------------------------------------------------------
-- Reference data (kept in production: not demo)
-- ---------------------------------------------------------------------------

insert into public.categories (id, label_fr, label_en, illustration, sort) values
  ('scolaire', 'Fournitures', 'School supplies', 'cahier', 1),
  ('vetements', 'Vêtements', 'Clothes', 'sandales', 2),
  ('hygiene', 'Hygiène', 'Hygiene', 'hygiene', 3),
  ('numerique', 'Numérique', 'Digital', 'numerique', 4),
  ('savoir', 'Savoir-faire', 'Know-how', 'savoir', 5);

insert into public.skills (id, label_fr, label_en, sort) values
  ('english', 'Anglais', 'English', 1),
  ('tutoring', 'Soutien scolaire', 'Tutoring', 2),
  ('computing', 'Informatique', 'Computing', 3),
  ('accounting', 'Comptabilité', 'Accounting', 4),
  ('sewing', 'Couture', 'Sewing', 5),
  ('health', 'Santé', 'Health', 6),
  ('music', 'Musique', 'Music', 7),
  ('diy', 'Bricolage', 'DIY', 8);

-- ---------------------------------------------------------------------------
-- Demo accounts
-- ---------------------------------------------------------------------------

create function pg_temp.demo_user(uid uuid, mail text, first text, initial text, country text, lang text)
returns void
language plpgsql
as $$
begin
  insert into auth.users (
    instance_id, id, aud, role, email, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    confirmation_token, recovery_token, email_change_token_new, email_change
  ) values (
    '00000000-0000-0000-0000-000000000000', uid, 'authenticated', 'authenticated', mail, now(),
    '{"provider": "email", "providers": ["email"]}',
    jsonb_build_object('first_name', first, 'language', lang, 'country_code', country),
    now() - interval '120 days', now(), '', '', '', ''
  );
  insert into auth.identities (id, user_id, provider_id, provider, identity_data, created_at, updated_at, last_sign_in_at)
  values (gen_random_uuid(), uid, uid::text, 'email',
          jsonb_build_object('sub', uid::text, 'email', mail, 'email_verified', true), now(), now(), now());
  update public.profiles
     set last_initial = initial, is_demo = true, adult_confirmed_at = now() - interval '120 days'
   where id = uid;
end;
$$;

select pg_temp.demo_user('a0000000-0000-4000-8000-000000000001', 'admin@lia.test', 'Nadia', 'L', 'BJ', 'fr');
select pg_temp.demo_user('a0000000-0000-4000-8000-000000000002', 'colombes@lia.test', 'Sylvie', 'H', 'BJ', 'fr');
select pg_temp.demo_user('a0000000-0000-4000-8000-000000000003', 'ayaba@lia.test', 'Ayaba', 'K', 'FR', 'fr');
select pg_temp.demo_user('a0000000-0000-4000-8000-000000000004', 'rodrigue@lia.test', 'Rodrigue', 'H', 'BJ', 'fr');
select pg_temp.demo_user('a0000000-0000-4000-8000-000000000005', 'sena@lia.test', 'Sèna', 'A', 'BJ', 'fr');
select pg_temp.demo_user('a0000000-0000-4000-8000-000000000006', 'herve@lia.test', 'Hervé', 'K', 'FR', 'fr');

update public.profiles set role = 'admin' where id = 'a0000000-0000-4000-8000-000000000001';
update public.profiles set city = 'Paris', phone = '+33612345678' where id = 'a0000000-0000-4000-8000-000000000003';
update public.profiles set city = 'Cotonou' where id in ('a0000000-0000-4000-8000-000000000004', 'a0000000-0000-4000-8000-000000000005');

-- ---------------------------------------------------------------------------
-- Associations
-- ---------------------------------------------------------------------------

insert into public.organizations (
  id, slug, name, short_name, kind, status, managed_by_lia, city, area, latitude, longitude,
  beneficiaries_count, beneficiaries_label, founded_year, story, mission, lead_name, staff_label,
  whatsapp_phone, visit_by, visit_date, verified_at, verified_by, published_at, published_by, is_demo
) values
  ('b0000000-0000-4000-8000-000000000001', 'les-colombes', 'Orphelinat Les Colombes', 'Les Colombes',
   'orphanage', 'active', false, 'Abomey-Calavi', 'Togoudo', 6.4861, 2.3389,
   38, '38 enfants de 3 à 16 ans', 2009,
   'Fondé en 2009 par une ancienne institutrice de Togoudo, l''orphelinat accueille des enfants confiés par les services sociaux de l''Atlantique. Les enfants vont à l''école publique du quartier. Ici, ils trouvent un toit, trois repas par jour, de l''aide pour les devoirs et beaucoup d''affection.',
   array['Scolariser chaque enfant jusqu''au BEPC', 'Trois repas par jour, dont un repas chaud', 'Préparer les grands à un métier : couture, informatique'],
   'Mme Sylvie Houénou, directrice', '6 éducatrices, 1 cuisinière', '+2290197123456',
   'Koffi (relais Lia)', current_date - 20, current_date - 17, 'a0000000-0000-4000-8000-000000000001',
   now() - interval '17 days', 'a0000000-0000-4000-8000-000000000001', true),
  ('b0000000-0000-4000-8000-000000000002', 'sainte-famille', 'Centre Sainte-Famille', 'Sainte-Famille',
   'day_centre', 'invited', true, 'Cotonou', 'Akpakpa', 6.3703, 2.4575,
   52, '52 enfants de 6 à 14 ans', 1998,
   'Un centre d''accueil de jour pour les enfants d''Akpakpa dont les parents travaillent au marché. Aide aux devoirs, cantine et bibliothèque.',
   array['Aide aux devoirs après l''école', 'Cantine du midi', 'Bibliothèque ouverte le samedi'],
   'Sœur Marthe Agbo, responsable', '4 animatrices, 12 bénévoles', null,
   'Koffi (relais Lia)', current_date - 348, current_date - 345, 'a0000000-0000-4000-8000-000000000001',
   now() - interval '345 days', 'a0000000-0000-4000-8000-000000000001', true),
  ('b0000000-0000-4000-8000-000000000003', 'petites-mains', 'Les Petites Mains', 'Petites Mains',
   'association', 'invited', true, 'Cotonou', 'Fidjrossè', 6.3553, 2.3683,
   70, '70 familles du quartier', 2016,
   'Une association de quartier qui collecte et redistribue vêtements et fournitures aux familles de Fidjrossè.',
   array['Vêtements et uniformes pour la rentrée', 'Kits scolaires'],
   'Rachidi Bello, coordinateur', '8 bénévoles', null,
   'Mireille (relais Lia)', current_date - 16, current_date - 14, 'a0000000-0000-4000-8000-000000000001',
   now() - interval '14 days', 'a0000000-0000-4000-8000-000000000001', true),
  -- Visit planned: not published, invisible to donors.
  ('b0000000-0000-4000-8000-000000000004', 'saint-joseph', 'Foyer Saint-Joseph', 'Saint-Joseph',
   'orphanage', 'invited', false, 'Porto-Novo', 'Ouando', 6.5042, 2.6200,
   19, '19 enfants', 2012,
   'Un foyer d''accueil pour enfants à Porto-Novo.',
   array['Hébergement', 'Scolarisation'],
   'Père Anselme Dossou', '3 salariés', null,
   null, current_date + 7, null, null, null, null, true),
  ('b0000000-0000-4000-8000-000000000005', 'espoir-parakou', 'Maison d''accueil Espoir', 'Espoir',
   'orphanage', 'invited', true, 'Parakou', 'Banikanni', 9.3530, 2.6230,
   24, '24 adolescents', 2005,
   'Une maison d''accueil pour adolescents à Parakou, avec un atelier de formation professionnelle.',
   array['Formation professionnelle', 'Soutien scolaire au collège'],
   'Mme Adjoa Sanni, directrice', '5 éducateurs', null,
   'Koffi (relais Lia)', current_date - 34, current_date - 32, 'a0000000-0000-4000-8000-000000000001',
   now() - interval '32 days', 'a0000000-0000-4000-8000-000000000001', true);

insert into public.org_members (org_id, user_id, role) values
  ('b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000002', 'manager');

insert into public.org_photos (org_id, illustration, caption, sort, no_identifiable_child, is_demo) values
  ('b0000000-0000-4000-8000-000000000001', 'cahier', 'La salle d''étude', 1, true, true),
  ('b0000000-0000-4000-8000-000000000001', 'sandales', 'La cour', 2, true, true),
  ('b0000000-0000-4000-8000-000000000001', 'numerique', 'Le coin informatique', 3, true, true),
  ('b0000000-0000-4000-8000-000000000002', 'cartable', 'La bibliothèque', 1, true, true),
  ('b0000000-0000-4000-8000-000000000002', 'hygiene', 'La cantine', 2, true, true),
  ('b0000000-0000-4000-8000-000000000003', 'sandales', 'Le local de distribution', 1, true, true),
  ('b0000000-0000-4000-8000-000000000005', 'savoir', 'L''atelier', 1, true, true);

insert into public.org_documents (org_id, kind, storage_path, verified_at, verified_by, uploaded_by, is_demo)
select o.id, d.kind::public.org_document_kind, o.id || '/demo-' || d.kind || '.pdf',
       o.verified_at, 'a0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000001', true
from public.organizations o
cross join (values ('declaration_receipt'), ('manager_id')) as d(kind)
where o.verified_at is not null;

insert into public.org_documents (org_id, kind, storage_path, verified_at, verified_by, uploaded_by, is_demo) values
  ('b0000000-0000-4000-8000-000000000001', 'orphanage_approval', 'b0000000-0000-4000-8000-000000000001/demo-orphanage_approval.pdf',
   current_date - 17, 'a0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000001', true);

-- Invitation code for Les Petites Mains: 246810 (test value, local only).
insert into public.invitation_codes (org_id, code_hash, for_name, for_phone, created_by)
values ('b0000000-0000-4000-8000-000000000003', extensions.crypt('246810', extensions.gen_salt('bf')),
        'Rachidi Bello', '+2290196000000', 'a0000000-0000-4000-8000-000000000001');

insert into public.join_requests (org_name, org_kind, city, manager_name, whatsapp_phone, message, status, internal_notes, org_id, is_demo, created_at) values
  ('Foyer Saint-Joseph', 'orphanage', 'Porto-Novo', 'Père Anselme Dossou', '+2290195000000',
   'Nous accueillons 19 enfants et aimerions rejoindre Lia.', 'visit_planned', 'Appelé. Visite prévue avec Koffi.',
   'b0000000-0000-4000-8000-000000000004', true, now() - interval '12 days'),
  ('Centre Béthel', 'association', 'Ouidah', 'Mme Estelle Ahouandjinou', '+2290194000000',
   'Bonjour, nous faisons du soutien scolaire pour 40 enfants.', 'to_call', null, null, true, now() - interval '1 day');

insert into public.org_support_tasks (org_id, kind, status, internal_notes, is_demo) values
  ('b0000000-0000-4000-8000-000000000001', 'documents_up_to_date', 'done', 'Récépissé et agrément vérifiés à la visite.', true),
  ('b0000000-0000-4000-8000-000000000001', 'mobile_money_account', 'in_progress', 'Compte MTN MoMo au nom de l''association : dossier déposé.', true),
  ('b0000000-0000-4000-8000-000000000001', 'app_training', 'done', 'Formation d''une heure avec Mme Houénou.', true),
  ('b0000000-0000-4000-8000-000000000003', 'app_training', 'todo', 'Pas de smartphone : compte géré par Lia pour l''instant.', true),
  ('b0000000-0000-4000-8000-000000000002', 'documents_up_to_date', 'todo', 'Vérification à renouveler : prévoir une visite ou un appel vidéo.', true);

-- ---------------------------------------------------------------------------
-- Needs
-- ---------------------------------------------------------------------------

insert into public.needs (id, org_id, kind, category_id, title, note, illustration, urgent, deadline, published_by_lia, is_demo) values
  ('c0000000-0000-4000-8000-000000000001', 'b0000000-0000-4000-8000-000000000001', 'object', 'scolaire', 'Cahiers grand format',
   'Grands carreaux, 96 pages. La rentrée a eu lieu le 21 septembre, les CM1 et CM2 en ont besoin en premier.', 'cahier', false, current_date + 30, false, true),
  ('c0000000-0000-4000-8000-000000000002', 'b0000000-0000-4000-8000-000000000001', 'object', 'vetements', 'Sandales enfants',
   'Pointures 28 à 36, fermées de préférence : les enfants marchent 2 km pour aller à l''école.', 'sandales', false, current_date + 45, false, true),
  ('c0000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000001', 'object', 'numerique', 'Ordinateurs portables',
   'Pour la salle d''étude. D''occasion, c''est très bien, s''ils démarrent et tiennent la charge.', 'numerique', true, current_date + 60, false, true),
  ('c0000000-0000-4000-8000-000000000004', 'b0000000-0000-4000-8000-000000000002', 'object', 'scolaire', 'Cartables',
   'Taille primaire, avec des bretelles rembourrées.', 'cartable', false, current_date + 30, true, true),
  ('c0000000-0000-4000-8000-000000000005', 'b0000000-0000-4000-8000-000000000002', 'object', 'hygiene', 'Savon et serviettes',
   'Un kit : un savon et une serviette de toilette.', 'hygiene', false, current_date + 30, true, true),
  ('c0000000-0000-4000-8000-000000000006', 'b0000000-0000-4000-8000-000000000003', 'object', 'vetements', 'Vêtements 2 à 10 ans',
   'Propres et sans trous. Les uniformes scolaires sont les bienvenus.', 'sandales', false, current_date + 40, true, true),
  ('c0000000-0000-4000-8000-000000000007', 'b0000000-0000-4000-8000-000000000004', 'object', 'hygiene', 'Kits d''hygiène',
   'Savon, brosse à dents, dentifrice.', 'hygiene', false, current_date + 40, true, true),
  ('c0000000-0000-4000-8000-000000000008', 'b0000000-0000-4000-8000-000000000005', 'skill', 'savoir', 'Cours d''anglais en visio',
   '2 heures par semaine, niveau collège. Idéal depuis la France.', 'savoir', false, null, true, true);

insert into public.need_items (id, need_id, label, unit_plural, unit_singular, quantity_wanted, quantity_received, weight_kg, is_demo) values
  -- 16 + the 10 delivered by Sèna below = 26 received, as in the prototype.
  ('d0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', 'Cahiers grand format', 'cahiers', 'cahier', 40, 16, 0.25, true),
  ('d0000000-0000-4000-8000-000000000002', 'c0000000-0000-4000-8000-000000000002', 'Sandales enfants', 'paires', 'paire', 12, 4, 0.40, true),
  ('d0000000-0000-4000-8000-000000000003', 'c0000000-0000-4000-8000-000000000003', 'Ordinateurs portables', 'ordinateurs', 'ordinateur', 3, 0, 2.20, true),
  ('d0000000-0000-4000-8000-000000000004', 'c0000000-0000-4000-8000-000000000004', 'Cartables', 'cartables', 'cartable', 30, 9, 0.60, true),
  ('d0000000-0000-4000-8000-000000000005', 'c0000000-0000-4000-8000-000000000005', 'Savon et serviettes', 'kits', 'kit', 60, 20, 0.30, true),
  ('d0000000-0000-4000-8000-000000000006', 'c0000000-0000-4000-8000-000000000006', 'Vêtements 2 à 10 ans', 'pièces', 'pièce', 80, 31, 0.25, true),
  ('d0000000-0000-4000-8000-000000000007', 'c0000000-0000-4000-8000-000000000007', 'Kits d''hygiène', 'kits', 'kit', 25, 0, 0.30, true),
  ('d0000000-0000-4000-8000-000000000008', 'c0000000-0000-4000-8000-000000000008', 'Bénévoles', 'bénévoles', 'bénévole', 4, 1, 0, true);

-- ---------------------------------------------------------------------------
-- Relay point, drop-off points, departures
-- ---------------------------------------------------------------------------

insert into public.relay_points (id, name, city, area, address, latitude, longitude, hours_label, delivery_weekday, is_demo) values
  ('e0000000-0000-4000-8000-000000000001', 'Point relais Lia de Fidjrossè', 'Cotonou', 'Fidjrossè',
   'Rue de la plage, à côté de la pharmacie', 6.3575, 2.3720,
   'Du lundi au samedi, de 9 h à 18 h. Notre équipe livre les associations chaque jeudi.', 4, true);

-- "12 octobre" (PostgreSQL has no French month names by default).
create function pg_temp.fr(d date) returns text language sql immutable as $$
  select extract(day from d)::int || ' ' || (array['janvier','février','mars','avril','mai','juin','juillet','août',
    'septembre','octobre','novembre','décembre'])[extract(month from d)::int];
$$;
create function pg_temp.fr_month(d date) returns text language sql immutable as $$
  select (array['janvier','février','mars','avril','mai','juin','juillet','août',
    'septembre','octobre','novembre','décembre'])[extract(month from d)::int];
$$;

-- Two slots a day for the next 14 days, Monday to Saturday (Benin time, UTC+1).
insert into public.relay_slots (relay_point_id, starts_at, ends_at, capacity, is_demo)
select 'e0000000-0000-4000-8000-000000000001',
       (d + s.start_at) at time zone 'Africa/Porto-Novo',
       (d + s.end_at) at time zone 'Africa/Porto-Novo',
       10, true
from generate_series(current_date + 1, current_date + 14, interval '1 day') as d
cross join (values (time '09:00', time '13:00'), (time '14:00', time '18:00')) as s(start_at, end_at)
where extract(isodow from d) < 7;

insert into public.drop_off_points (mode, city, name, address, hours_label, country_code, is_demo) values
  ('grouped_parcel', 'Paris 18e', 'Afro Market', '12 rue Myrha', 'Du mardi au samedi, 10 h à 19 h', 'FR', true),
  ('grouped_parcel', 'Lyon 7e', 'Association Racines', '4 rue Béchevelin', 'Le samedi, 10 h à 16 h', 'FR', true),
  ('grouped_parcel', 'Marseille 3e', 'Épicerie Dantokpa', '88 bd National', 'Du lundi au samedi', 'FR', true),
  ('grouped_parcel', 'Bruxelles', 'Maison des Béninois', 'Ixelles', 'Mercredi et samedi', 'BE', true),
  ('coach', 'Lomé', 'Gare routière d''Agbalépédogan', 'Guichet partenaire', '8 h à 16 h', 'TG', true);

insert into public.departures (id, mode, title, deposit_deadline, departure_date, arrival_label, arrival_date,
  price_per_kg, flat_price, currency, capacity_kg, booked_kg, availability_label, traveller_name, route_label, meeting_label, is_demo) values
  ('f0000000-0000-4000-8000-000000000001', 'grouped_parcel', 'Colis groupé · ' || pg_temp.fr_month(current_date + 15),
   current_date + 11, current_date + 15, 'vers le ' || pg_temp.fr(current_date + 22), current_date + 22,
   700, null, 'EUR', 480, 300, '180 kg encore disponibles', null, 'Paris CDG → Cotonou', null, true),
  ('f0000000-0000-4000-8000-000000000002', 'grouped_parcel', 'Colis groupé · ' || pg_temp.fr_month(current_date + 43),
   current_date + 39, current_date + 43, 'vers le ' || pg_temp.fr(current_date + 50), current_date + 50,
   700, null, 'EUR', 480, 40, 'Places ouvertes', null, 'Paris CDG → Cotonou', null, true),
  ('f0000000-0000-4000-8000-000000000003', 'sea_container', 'Conteneur maritime · hiver',
   current_date + 62, current_date + 67, 'fin janvier', null,
   200, null, 'EUR', 3000, 900, 'Pour les gros volumes : vêtements, livres', null, 'Le Havre → Cotonou', null, true),
  ('f0000000-0000-4000-8000-000000000004', 'suitcase', 'Koffi part à Cotonou',
   current_date + 13, current_date + 15, 'le ' || pg_temp.fr(current_date + 15), current_date + 15,
   0, null, 'EUR', 20, 8, '12 kg libres', 'Koffi D.', 'Paris CDG → Cotonou', 'Remise à Paris 11e ou à Montreuil', true),
  ('f0000000-0000-4000-8000-000000000005', 'suitcase', 'Mireille part à Cotonou',
   current_date + 22, current_date + 24, 'le ' || pg_temp.fr(current_date + 24), current_date + 24,
   0, null, 'EUR', 10, 2, '8 kg libres', 'Mireille A.', 'Lyon → Cotonou via Paris', 'Remise à Lyon 7e', true),
  ('f0000000-0000-4000-8000-000000000006', 'coach', 'Car du mardi',
   current_date + 1, current_date + 1, 'le lendemain', current_date + 2,
   null, 2000, 'XOF', null, 0, 'Tous les mardis et vendredis', null, 'Lomé → Cotonou', null, true),
  ('f0000000-0000-4000-8000-000000000007', 'coach', 'Car du vendredi',
   current_date + 4, current_date + 4, 'le lendemain', current_date + 5,
   null, 2000, 'XOF', null, 0, 'Tous les mardis et vendredis', null, 'Lomé → Cotonou', null, true);

-- ---------------------------------------------------------------------------
-- Offers (object donations) with their history
-- ---------------------------------------------------------------------------

-- Sèna: 10 notebooks at the relay point, delivered.
insert into public.offers (id, donor_id, org_id, need_id, mode, status, message, relay_slot_id, is_demo, created_at)
values ('10000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000005',
        'b0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', 'relay', 'proposed',
        'Ils sont neufs, achetés au marché de Tokpa.',
        (select id from public.relay_slots order by starts_at limit 1), true, now() - interval '3 days');
insert into public.offer_items values ('10000000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-000000000001', 10);
update public.offers set status = 'accepted' where id = '10000000-0000-4000-8000-000000000001';
update public.offers set status = 'dropped_off' where id = '10000000-0000-4000-8000-000000000001';
update public.offers set status = 'delivered' where id = '10000000-0000-4000-8000-000000000001';

-- Rodrigue: 6 pairs of sandals by hand, waiting for an answer.
insert into public.offers (id, donor_id, org_id, need_id, mode, status, message, proposed_date, is_demo, created_at)
values ('10000000-0000-4000-8000-000000000002', 'a0000000-0000-4000-8000-000000000004',
        'b0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000002', 'in_person', 'proposed',
        'Je peux passer samedi matin.', current_date + 4, true, now() - interval '2 hours');
insert into public.offer_items values ('10000000-0000-4000-8000-000000000002', 'd0000000-0000-4000-8000-000000000002', 6);

-- Ayaba (France): 10 notebooks in the grouped parcel, dropped off in Paris 18e.
insert into public.offers (id, donor_id, org_id, need_id, mode, status, departure_id, drop_off_point_id,
  estimated_weight_kg, tracking_code, is_demo, created_at)
values ('10000000-0000-4000-8000-000000000003', 'a0000000-0000-4000-8000-000000000003',
        'b0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', 'grouped_parcel', 'proposed',
        'f0000000-0000-4000-8000-000000000001',
        (select id from public.drop_off_points where city = 'Paris 18e'), 2.5, 'LIA-2609-417', true, now() - interval '1 day');
insert into public.offer_items values ('10000000-0000-4000-8000-000000000003', 'd0000000-0000-4000-8000-000000000001', 10);
update public.offers set status = 'accepted' where id = '10000000-0000-4000-8000-000000000003';
update public.offers set status = 'dropped_off' where id = '10000000-0000-4000-8000-000000000003';

insert into public.departure_registrations (departure_id, donor_id, offer_id, drop_off_point_id, weight_kg, is_demo)
select 'f0000000-0000-4000-8000-000000000001', donor_id, id, drop_off_point_id, estimated_weight_kg, true
from public.offers where id = '10000000-0000-4000-8000-000000000003';
-- Keep the prototype's "180 kg encore disponibles".
update public.departures set booked_kg = 300 where id = 'f0000000-0000-4000-8000-000000000001';

-- ---------------------------------------------------------------------------
-- News and events
-- ---------------------------------------------------------------------------

insert into public.posts (org_id, body, illustrations, published_at, is_demo) values
  ('b0000000-0000-4000-8000-000000000001',
   'Les 26 premiers cahiers sont arrivés ! Merci aux 9 donateurs : toute la classe de CM1 est équipée.',
   array['cahier'], now() - interval '3 hours', true),
  ('b0000000-0000-4000-8000-000000000003',
   'Belle distribution samedi : 64 enfants du quartier sont repartis habillés pour la rentrée.',
   array['sandales', 'cartable'], now() - interval '1 day', true);

insert into public.post_thanks (post_id, user_id)
select p.id, u.id from public.posts p
cross join (values ('a0000000-0000-4000-8000-000000000004'::uuid), ('a0000000-0000-4000-8000-000000000005'::uuid)) as u(id);

insert into public.events (id, org_id, title, description, starts_at, ends_at, place, online, illustration,
  goal_amount, currency, volunteers_wanted, spots_left, is_demo) values
  ('20000000-0000-4000-8000-000000000001', 'b0000000-0000-4000-8000-000000000001', 'Atelier couture pour les grandes',
   'Douze adolescentes vont apprendre à coudre avec Mme Dah, couturière au marché Dantokpa. Il nous faut du tissu, du fil et deux machines en location.',
   (current_date + 18 + time '09:00') at time zone 'Africa/Porto-Novo',
   (current_date + 18 + time '13:00') at time zone 'Africa/Porto-Novo',
   'Orphelinat Les Colombes, Togoudo', false, 'etiquette', 150000, 'XOF', '2 bénévoles qui savent coudre', 2, true),
  ('20000000-0000-4000-8000-000000000002', 'b0000000-0000-4000-8000-000000000002', 'Samedi lecture et contes',
   'Une conteuse et des lectures à voix haute pour 52 enfants. Chacun repartira avec un livre à lui.',
   (current_date + 25 + time '14:00') at time zone 'Africa/Porto-Novo',
   (current_date + 25 + time '17:00') at time zone 'Africa/Porto-Novo',
   'Centre Sainte-Famille, Akpakpa', false, 'savoir', 60000, 'XOF', 'Des lecteurs et lectrices bénévoles', 7, true),
  ('20000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000005', 'Rencontre en visio avec la directrice',
   'Une heure pour découvrir la Maison d''accueil Espoir, ses projets, et poser toutes vos questions. Pensé pour les Béninois de l''extérieur.',
   (current_date + 9 + time '19:00') at time zone 'Europe/Paris',
   (current_date + 9 + time '20:00') at time zone 'Europe/Paris',
   'En ligne', true, 'numerique', null, 'XOF', null, null, true);

insert into public.event_budget_lines (event_id, label, amount, sort, is_demo) values
  ('20000000-0000-4000-8000-000000000001', 'Tissu et mercerie', 60000, 1, true),
  ('20000000-0000-4000-8000-000000000001', 'Location de 2 machines', 50000, 2, true),
  ('20000000-0000-4000-8000-000000000001', 'Couturière, 4 samedis', 40000, 3, true),
  ('20000000-0000-4000-8000-000000000002', '52 livres jeunesse', 46800, 1, true),
  ('20000000-0000-4000-8000-000000000002', 'Goûter', 13200, 2, true);

insert into public.event_participations (event_id, user_id, kind) values
  ('20000000-0000-4000-8000-000000000003', 'a0000000-0000-4000-8000-000000000003', 'attend');

-- ---------------------------------------------------------------------------
-- Money: donations, contributions, payments, receipts
-- ---------------------------------------------------------------------------

-- Collection "3 ordinateurs pour Les Colombes", started by Ayaba.
insert into public.collections (id, code, organizer_id, org_id, need_id, title, message, goal_amount, currency, ends_on, is_demo)
values ('30000000-0000-4000-8000-000000000001', 'colombes3pc', 'a0000000-0000-4000-8000-000000000003',
        'b0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000003',
        'Trois ordinateurs pour Les Colombes',
        'La famille, les amis, les collègues : ensemble, on équipe la salle d''étude. L''argent va directement à l''orphelinat.',
        450000, 'XOF', current_date + 30, true);

insert into public.donations (donor_id, org_id, need_id, collection_id, event_id, amount, currency, provider, status, show_name, paid_at, created_at, is_demo)
values
  -- Ayaba's year (euros), as in the "Moi" chart.
  ('a0000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000001', null, null, null, 800, 'EUR', 'helloasso', 'succeeded', true, now() - interval '80 days', now() - interval '80 days', true),
  ('a0000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000002', null, null, null, 1000, 'EUR', 'helloasso', 'succeeded', true, now() - interval '50 days', now() - interval '50 days', true),
  ('a0000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000003', null, null, null, 1300, 'EUR', 'helloasso', 'succeeded', true, now() - interval '40 days', now() - interval '40 days', true),
  ('a0000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000001', 'c0000000-0000-4000-8000-000000000001', null, null, 1500, 'EUR', 'helloasso', 'succeeded', true, now() - interval '20 days', now() - interval '20 days', true),
  ('a0000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000005', null, null, null, 1000, 'EUR', 'helloasso', 'succeeded', true, now() - interval '12 days', now() - interval '12 days', true),
  ('a0000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000001', null, '30000000-0000-4000-8000-000000000001', null, 7600, 'EUR', 'helloasso', 'succeeded', true, now() - interval '6 days', now() - interval '6 days', true),
  -- Other participants of the collection (F CFA).
  ('a0000000-0000-4000-8000-000000000006', 'b0000000-0000-4000-8000-000000000001', null, '30000000-0000-4000-8000-000000000001', null, 4600, 'EUR', 'helloasso', 'succeeded', true, now() - interval '5 days', now() - interval '5 days', true),
  ('a0000000-0000-4000-8000-000000000005', 'b0000000-0000-4000-8000-000000000001', null, '30000000-0000-4000-8000-000000000001', null, 10000, 'XOF', 'fedapay', 'succeeded', true, now() - interval '4 days', now() - interval '4 days', true),
  ('a0000000-0000-4000-8000-000000000004', 'b0000000-0000-4000-8000-000000000001', null, '30000000-0000-4000-8000-000000000001', null, 20000, 'XOF', 'fedapay', 'succeeded', false, now() - interval '3 days', now() - interval '3 days', true),
  -- Event sponsors.
  ('a0000000-0000-4000-8000-000000000004', 'b0000000-0000-4000-8000-000000000001', null, null, '20000000-0000-4000-8000-000000000001', 50000, 'XOF', 'fedapay', 'succeeded', true, now() - interval '9 days', now() - interval '9 days', true),
  ('a0000000-0000-4000-8000-000000000005', 'b0000000-0000-4000-8000-000000000001', null, null, '20000000-0000-4000-8000-000000000001', 26000, 'XOF', 'manual', 'succeeded', true, now() - interval '7 days', now() - interval '7 days', true),
  ('a0000000-0000-4000-8000-000000000006', 'b0000000-0000-4000-8000-000000000001', null, null, '20000000-0000-4000-8000-000000000001', 3050, 'EUR', 'helloasso', 'succeeded', true, now() - interval '2 days', now() - interval '2 days', true),
  ('a0000000-0000-4000-8000-000000000005', 'b0000000-0000-4000-8000-000000000002', null, null, '20000000-0000-4000-8000-000000000002', 12500, 'XOF', 'manual', 'succeeded', true, now() - interval '1 day', now() - interval '1 day', true);

-- A voluntary contribution to Lia on one of Ayaba's donations.
insert into public.voluntary_contributions (donation_id, donor_id, amount, currency, is_demo)
select id, donor_id, 200, 'EUR', true from public.donations
where donor_id = 'a0000000-0000-4000-8000-000000000003' and amount = 1500 and is_demo;

insert into public.payments (donation_id, provider, status, amount, currency, provider_reference, is_demo)
select d.id, d.provider, 'succeeded', d.amount + coalesce(vc.amount, 0), d.currency,
       case when d.provider = 'manual' then null else 'demo-' || d.reference end, true
from public.donations d
left join public.voluntary_contributions vc on vc.donation_id = d.id
where d.status = 'succeeded' and d.is_demo;

insert into public.receipts (donation_id, donor_id, donation_amount, contribution_amount, currency, issued_at, is_demo)
select d.id, d.donor_id, d.amount, coalesce(vc.amount, 0), d.currency, d.paid_at, true
from public.donations d
left join public.voluntary_contributions vc on vc.donation_id = d.id
where d.status = 'succeeded' and d.is_demo;

-- A manual Mobile Money payment waiting for the team's validation.
insert into public.donations (id, donor_id, org_id, need_id, amount, currency, provider, status, is_demo, created_at)
values ('40000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000004',
        'b0000000-0000-4000-8000-000000000003', 'c0000000-0000-4000-8000-000000000006',
        15000, 'XOF', 'manual', 'pending', true, now() - interval '30 minutes');
insert into public.payments (donation_id, provider, status, amount, currency, transaction_number, is_demo)
values ('40000000-0000-4000-8000-000000000001', 'manual', 'submitted', 15000, 'XOF', '552918', true);

-- ---------------------------------------------------------------------------
-- Monthly sponsorship (child protection: chosen first name, no photo)
-- ---------------------------------------------------------------------------

insert into public.sponsored_children (id, org_id, chosen_first_name, grade, progress_note, progress_updated_at, is_demo) values
  ('50000000-0000-4000-8000-000000000001', 'b0000000-0000-4000-8000-000000000001', 'Espérance', 'CM1',
   'Bonne rentrée. Elle aime la lecture et progresse en calcul.', now() - interval '5 days', true),
  ('50000000-0000-4000-8000-000000000002', 'b0000000-0000-4000-8000-000000000001', 'Josué', 'CE2', null, null, true);

insert into public.sponsorships (id, donor_id, org_id, kind, child_id, amount, currency, day_of_month, is_demo, created_at) values
  ('60000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000001',
   'child_schooling', '50000000-0000-4000-8000-000000000001', 1500, 'EUR', 5, true, now() - interval '25 days');

insert into public.sponsorship_installments (sponsorship_id, due_date, status, is_demo) values
  ('60000000-0000-4000-8000-000000000001', date_trunc('month', current_date)::date + 4, 'paid', true),
  ('60000000-0000-4000-8000-000000000001', (date_trunc('month', current_date) + interval '1 month')::date + 4, 'due', true);

-- ---------------------------------------------------------------------------
-- Skills volunteering
-- ---------------------------------------------------------------------------

insert into public.missions (org_id, need_id, skill_id, title, description, remote, hours_per_week, spots, is_demo) values
  ('b0000000-0000-4000-8000-000000000005', 'c0000000-0000-4000-8000-000000000008', 'english', 'Cours d''anglais en visio',
   'Espoir · Parakou · 2 h par semaine, en ligne. Niveau collège.', true, 2, 3, true),
  ('b0000000-0000-4000-8000-000000000001', null, 'computing', 'Initiation à l''ordinateur',
   'Les Colombes · dès l''arrivée des ordinateurs, en ligne.', true, 1, 2, true),
  ('b0000000-0000-4000-8000-000000000001', null, 'sewing', 'Atelier couture',
   'Les Colombes · sur place à Togoudo, le jour de l''atelier.', false, 4, 2, true),
  ('b0000000-0000-4000-8000-000000000003', null, 'accounting', 'Tenir les comptes de l''association',
   'Petites Mains · 1 h par mois, en ligne.', true, 0.3, 1, true);

insert into public.volunteer_profiles (user_id, skills, hours_per_month, remote, country_code) values
  ('a0000000-0000-4000-8000-000000000003', array['english', 'accounting'], 8, true, 'FR');

-- ---------------------------------------------------------------------------
-- Follows, messages, notifications
-- ---------------------------------------------------------------------------

insert into public.follows (user_id, org_id) values
  ('a0000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000001'),
  ('a0000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000005'),
  ('a0000000-0000-4000-8000-000000000005', 'b0000000-0000-4000-8000-000000000001');

insert into public.conversations (id, kind, donor_id, org_id, is_demo) values
  ('70000000-0000-4000-8000-000000000001', 'donor_org', 'a0000000-0000-4000-8000-000000000003', 'b0000000-0000-4000-8000-000000000001', true),
  ('70000000-0000-4000-8000-000000000002', 'lia_support', 'a0000000-0000-4000-8000-000000000003', null, true);

insert into public.messages (conversation_id, sender_id, body, is_demo, created_at) values
  ('70000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000002', 'Bonjour Ayaba, bonne arrivée sur Lia et merci pour votre proposition.', true, now() - interval '32 minutes'),
  ('70000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000003', 'Avec plaisir. Je dépose à Paris 18e samedi.', true, now() - interval '20 minutes'),
  ('70000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000002', 'Parfait. Pouvez-vous mettre les cahiers dans un sac plastique ? Il pleut beaucoup en ce moment chez nous.', true, now() - interval '14 minutes'),
  ('70000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000003', 'Bien sûr, c''est noté.', true, now() - interval '9 minutes'),
  ('70000000-0000-4000-8000-000000000002', 'a0000000-0000-4000-8000-000000000001', 'Bonne arrivée sur Lia ! Une question ? Écrivez-nous ici, nous répondons dans la journée.', true, now() - interval '100 days');

insert into public.notifications (user_id, kind, title, body, route, is_demo, created_at, read_at) values
  ('a0000000-0000-4000-8000-000000000003', 'offer_accepted', 'Les Colombes ont accepté vos cahiers',
   'Déposez-les à Paris 18e avant le ' || pg_temp.fr(current_date + 11) || '.',
   '/tracking/10000000-0000-4000-8000-000000000003', true, now() - interval '20 hours', null),
  ('a0000000-0000-4000-8000-000000000003', 'new_post', 'Nouvelles des Colombes', 'Les 26 premiers cahiers sont arrivés !',
   '/a/les-colombes?tab=news', true, now() - interval '3 hours', null),
  ('a0000000-0000-4000-8000-000000000003', 'collection_progress', 'Votre collecte avance', 'Hervé K. vient de participer.',
   '/c/colombes3pc', true, now() - interval '5 days', now() - interval '4 days');

select set_config('request.jwt.claims', '', false);
