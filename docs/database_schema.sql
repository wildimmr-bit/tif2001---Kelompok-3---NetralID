-- Skema basis data HitungIn (PostgreSQL).
-- Dihasilkan dari database produksi dengan scripts/export-schema.js.
-- Jalankan pada database KOSONG. Tidak idempoten untuk ALTER TABLE.

CREATE TABLE IF NOT EXISTS audit_log (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  actor_id uuid,
  action character varying(40) NOT NULL,
  target_id uuid,
  detail character varying(200),
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT audit_log_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS business_settings (
  user_id uuid NOT NULL,
  business_name character varying(100),
  culinary_category character varying(60),
  whatsapp character varying(20),
  address character varying(300),
  default_gas numeric NOT NULL DEFAULT 0,
  default_labor numeric NOT NULL DEFAULT 0,
  default_waste numeric NOT NULL DEFAULT 5,
  default_margin numeric NOT NULL DEFAULT 30,
  fee_shopee numeric NOT NULL DEFAULT 25,
  fee_gofood numeric NOT NULL DEFAULT 20,
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT business_settings_default_gas_check CHECK ((default_gas >= (0)::numeric)),
  CONSTRAINT business_settings_default_labor_check CHECK ((default_labor >= (0)::numeric)),
  CONSTRAINT business_settings_default_margin_check CHECK (((default_margin >= (0)::numeric) AND (default_margin <= (80)::numeric))),
  CONSTRAINT business_settings_default_waste_check CHECK (((default_waste >= (0)::numeric) AND (default_waste <= (30)::numeric))),
  CONSTRAINT business_settings_fee_gofood_check CHECK (((fee_gofood >= (0)::numeric) AND (fee_gofood <= (50)::numeric))),
  CONSTRAINT business_settings_fee_shopee_check CHECK (((fee_shopee >= (0)::numeric) AND (fee_shopee <= (50)::numeric))),
  CONSTRAINT business_settings_pkey PRIMARY KEY (user_id)
);

CREATE TABLE IF NOT EXISTS cash_entries (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  entry_date date NOT NULL,
  type character varying(10) NOT NULL,
  category character varying(40) NOT NULL,
  amount numeric(14,2) NOT NULL,
  note character varying(200),
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT cash_entries_amount_check CHECK ((amount > (0)::numeric)),
  CONSTRAINT cash_entries_type_check CHECK (((type)::text = ANY ((ARRAY['masuk'::character varying, 'keluar'::character varying])::text[]))),
  CONSTRAINT cash_entries_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS categories (
  id SERIAL,
  name character varying(100) NOT NULL,
  CONSTRAINT categories_pkey PRIMARY KEY (id),
  CONSTRAINT categories_name_key UNIQUE (name)
);

CREATE TABLE IF NOT EXISTS chat_messages (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  body character varying(500) NOT NULL,
  hidden boolean NOT NULL DEFAULT false,
  hidden_by uuid,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT chat_messages_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS chat_reports (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  message_id uuid NOT NULL,
  reporter_id uuid NOT NULL,
  reason character varying(200),
  resolved boolean NOT NULL DEFAULT false,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT chat_reports_pkey PRIMARY KEY (id),
  CONSTRAINT chat_reports_message_id_reporter_id_key UNIQUE (message_id, reporter_id)
);

CREATE TABLE IF NOT EXISTS email_verifications (
  user_id uuid NOT NULL,
  code_hash character varying(100) NOT NULL,
  expires_at timestamp with time zone NOT NULL,
  attempts integer NOT NULL DEFAULT 0,
  last_sent_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT email_verifications_pkey PRIMARY KEY (user_id)
);

CREATE TABLE IF NOT EXISTS forum_replies (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  topic_id uuid NOT NULL,
  user_id uuid NOT NULL,
  body character varying(1000) NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT forum_replies_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS forum_topics (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  title character varying(120) NOT NULL,
  body character varying(2000) NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT forum_topics_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS ingredient_price_history (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  ingredient_id uuid NOT NULL,
  purchase_unit character varying(10) NOT NULL,
  purchase_qty numeric(12,3) NOT NULL,
  purchase_price numeric(14,2) NOT NULL,
  price_per_base numeric(18,6) NOT NULL,
  recorded_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT ingredient_price_history_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS ingredients (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  name character varying(100) NOT NULL,
  purchase_unit character varying(10) NOT NULL,
  purchase_qty numeric(12,3) NOT NULL,
  purchase_price numeric(14,2) NOT NULL,
  price_per_base numeric(18,6) NOT NULL,
  created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  category_id integer,
  image_url text,
  CONSTRAINT ingredients_price_per_base_check CHECK ((price_per_base >= (0)::numeric)),
  CONSTRAINT ingredients_purchase_price_check CHECK ((purchase_price >= (0)::numeric)),
  CONSTRAINT ingredients_purchase_qty_check CHECK ((purchase_qty > (0)::numeric)),
  CONSTRAINT ingredients_purchase_unit_check CHECK (((purchase_unit)::text = ANY ((ARRAY['kg'::character varying, 'gram'::character varying, 'ons'::character varying, 'liter'::character varying, 'ml'::character varying, 'butir'::character varying])::text[]))),
  CONSTRAINT ingredients_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS playing_with_neon (
  id SERIAL,
  name text NOT NULL,
  value real,
  CONSTRAINT playing_with_neon_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS product_ingredients (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  product_id uuid NOT NULL,
  ingredient_id uuid NOT NULL,
  qty numeric NOT NULL,
  CONSTRAINT product_ingredients_qty_check CHECK ((qty > (0)::numeric)),
  CONSTRAINT product_ingredients_pkey PRIMARY KEY (id),
  CONSTRAINT product_ingredients_product_id_ingredient_id_key UNIQUE (product_id, ingredient_id)
);

CREATE TABLE IF NOT EXISTS products (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  name character varying(100) NOT NULL,
  gas_cost numeric NOT NULL DEFAULT 0,
  labor_cost numeric NOT NULL DEFAULT 0,
  waste_percent numeric NOT NULL DEFAULT 0,
  margin_percent numeric NOT NULL DEFAULT 30,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now(),
  CONSTRAINT products_gas_cost_check CHECK ((gas_cost >= (0)::numeric)),
  CONSTRAINT products_labor_cost_check CHECK ((labor_cost >= (0)::numeric)),
  CONSTRAINT products_margin_percent_check CHECK (((margin_percent >= (0)::numeric) AND (margin_percent <= (80)::numeric))),
  CONSTRAINT products_waste_percent_check CHECK (((waste_percent >= (0)::numeric) AND (waste_percent <= (30)::numeric))),
  CONSTRAINT products_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS users (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  name character varying(100) NOT NULL,
  email character varying(150) NOT NULL,
  password character varying(255) NOT NULL,
  role character varying(20) DEFAULT 'user'::character varying,
  created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
  avatar_url text,
  is_active boolean NOT NULL DEFAULT true,
  muted_until timestamp with time zone,
  email_verified boolean NOT NULL DEFAULT false,
  CONSTRAINT users_role_check CHECK (((role)::text = ANY ((ARRAY['user'::character varying, 'admin'::character varying, 'super_admin'::character varying])::text[]))),
  CONSTRAINT users_pkey PRIMARY KEY (id),
  CONSTRAINT users_email_key UNIQUE (email)
);

ALTER TABLE audit_log ADD CONSTRAINT audit_log_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES users(id) ON DELETE SET NULL;
ALTER TABLE business_settings ADD CONSTRAINT business_settings_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE cash_entries ADD CONSTRAINT cash_entries_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE chat_messages ADD CONSTRAINT chat_messages_hidden_by_fkey FOREIGN KEY (hidden_by) REFERENCES users(id) ON DELETE SET NULL;
ALTER TABLE chat_messages ADD CONSTRAINT chat_messages_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE chat_reports ADD CONSTRAINT chat_reports_message_id_fkey FOREIGN KEY (message_id) REFERENCES chat_messages(id) ON DELETE CASCADE;
ALTER TABLE chat_reports ADD CONSTRAINT chat_reports_reporter_id_fkey FOREIGN KEY (reporter_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE email_verifications ADD CONSTRAINT email_verifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE forum_replies ADD CONSTRAINT forum_replies_topic_id_fkey FOREIGN KEY (topic_id) REFERENCES forum_topics(id) ON DELETE CASCADE;
ALTER TABLE forum_replies ADD CONSTRAINT forum_replies_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE forum_topics ADD CONSTRAINT forum_topics_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE ingredient_price_history ADD CONSTRAINT ingredient_price_history_ingredient_id_fkey FOREIGN KEY (ingredient_id) REFERENCES ingredients(id) ON DELETE CASCADE;
ALTER TABLE ingredients ADD CONSTRAINT ingredients_category_id_fkey FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL;
ALTER TABLE ingredients ADD CONSTRAINT ingredients_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;
ALTER TABLE product_ingredients ADD CONSTRAINT product_ingredients_ingredient_id_fkey FOREIGN KEY (ingredient_id) REFERENCES ingredients(id) ON DELETE RESTRICT;
ALTER TABLE product_ingredients ADD CONSTRAINT product_ingredients_product_id_fkey FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE;
ALTER TABLE products ADD CONSTRAINT products_user_id_fkey FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS idx_cash_user_date ON public.cash_entries USING btree (user_id, entry_date);
CREATE INDEX IF NOT EXISTS idx_chat_created ON public.chat_messages USING btree (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_replies_topic ON public.forum_replies USING btree (topic_id, created_at);
CREATE INDEX IF NOT EXISTS idx_topics_created ON public.forum_topics USING btree (created_at DESC);
CREATE INDEX IF NOT EXISTS ingredient_price_history_idx ON public.ingredient_price_history USING btree (ingredient_id, recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_ingredients_category_id ON public.ingredients USING btree (category_id);
CREATE UNIQUE INDEX IF NOT EXISTS ingredients_user_name_idx ON public.ingredients USING btree (user_id, lower((name)::text));
CREATE INDEX IF NOT EXISTS idx_products_user ON public.products USING btree (user_id);
CREATE UNIQUE INDEX IF NOT EXISTS users_email_lower_key ON public.users USING btree (lower((email)::text));
