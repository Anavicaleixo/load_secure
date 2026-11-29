import '../../shared/data/provided_cargo_data.dart';

/// Schema do Supabase — LoadSecure.
/// Copie o script para o SQL Editor do painel do Supabase e execute uma vez.
abstract class SqlScripts {
  static const String schema = r'''
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  company text,
  phone text,
  role text not null default 'operator',
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.sectors (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  description text,
  created_at timestamptz not null default now()
);
alter table public.sectors add column if not exists user_id uuid references auth.users(id) on delete cascade;

create table if not exists public.machines (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  type text not null,
  sector_id uuid references public.sectors(id) on delete set null,
  status text not null default 'offline' check (status in ('online', 'offline', 'maintenance', 'alert')),
  efficiency double precision not null default 0 check (efficiency between 0 and 100),
  temperature double precision not null default 0,
  up_time_minutes integer not null default 0,
  last_maintenance timestamptz not null default now(),
  image_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.machines add column if not exists user_id uuid references auth.users(id) on delete cascade;

create table if not exists public.alerts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  machine_id uuid references public.machines(id) on delete cascade,
  type text not null,
  message text not null,
  severity text not null default 'info' check (severity in ('info', 'warning', 'critical')),
  resolved boolean not null default false,
  resolved_at timestamptz,
  created_at timestamptz not null default now()
);
alter table public.alerts add column if not exists user_id uuid references auth.users(id) on delete cascade;

create table if not exists public.cargos (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  category text not null default 'Geral',
  destination text not null default '',
  risk_level text not null default 'Médio' check (risk_level in ('Baixo', 'Médio', 'Alto', 'Crítico')),
  fragility_level text not null default 'Média' check (fragility_level in ('Baixa', 'Média', 'Alta')),
  package_type text not null default 'Caixa',
  weight_kg double precision not null default 0 check (weight_kg >= 0),
  handling_instructions text,
  qr_code text not null,
  status text not null default 'Em trânsito' check (status in ('Em trânsito', 'Entregue', 'Atenção', 'Aguardando coleta')),
  movement_count integer not null default 0,
  impact_count integer not null default 0,
  max_impact_g double precision not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, qr_code)
);
alter table public.cargos add column if not exists destination text not null default '';
alter table public.cargos drop constraint if exists cargos_status_check;
alter table public.cargos add constraint cargos_status_check
  check (status in ('Em trânsito', 'Entregue', 'Atenção', 'Aguardando coleta'));

create table if not exists public.cargo_movements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  cargo_id uuid not null references public.cargos(id) on delete cascade,
  location text not null,
  latitude double precision,
  longitude double precision,
  recorded_at timestamptz not null default now()
);

create table if not exists public.cargo_impacts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  cargo_id uuid not null references public.cargos(id) on delete cascade,
  location text not null,
  impact_g double precision not null check (impact_g >= 0),
  severity text not null default 'Médio' check (severity in ('Baixo', 'Médio', 'Alto', 'Crítico')),
  recorded_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.sectors enable row level security;
alter table public.machines enable row level security;
alter table public.alerts enable row level security;
alter table public.cargos enable row level security;
alter table public.cargo_movements enable row level security;
alter table public.cargo_impacts enable row level security;

drop policy if exists "Usuário vê seu próprio perfil" on public.profiles;
drop policy if exists "Usuário atualiza seu próprio perfil" on public.profiles;
drop policy if exists "profiles_owner_access" on public.profiles;
create policy "profiles_owner_access" on public.profiles
  for all to authenticated using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "Usuários autenticados visualizam setores" on public.sectors;
drop policy if exists "Usuários autenticados gerenciam setores" on public.sectors;
drop policy if exists "sectors_owner_access" on public.sectors;
create policy "sectors_owner_access" on public.sectors
  for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Usuários autenticados visualizam máquinas" on public.machines;
drop policy if exists "Usuários autenticados gerenciam máquinas" on public.machines;
drop policy if exists "machines_owner_access" on public.machines;
create policy "machines_owner_access" on public.machines
  for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Usuários autenticados visualizam alertas" on public.alerts;
drop policy if exists "Usuários autenticados gerenciam alertas" on public.alerts;
drop policy if exists "alerts_owner_access" on public.alerts;
create policy "alerts_owner_access" on public.alerts
  for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "cargos_owner_access" on public.cargos;
create policy "cargos_owner_access" on public.cargos
  for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "cargo_movements_owner_access" on public.cargo_movements;
create policy "cargo_movements_owner_access" on public.cargo_movements
  for all to authenticated
  using (
    auth.uid() = user_id and exists (
      select 1 from public.cargos
      where id = cargo_movements.cargo_id and user_id = auth.uid()
    )
  )
  with check (
    auth.uid() = user_id and exists (
      select 1 from public.cargos
      where id = cargo_movements.cargo_id and user_id = auth.uid()
    )
  );
drop policy if exists "cargo_impacts_owner_access" on public.cargo_impacts;
create policy "cargo_impacts_owner_access" on public.cargo_impacts
  for all to authenticated
  using (
    auth.uid() = user_id and exists (
      select 1 from public.cargos
      where id = cargo_impacts.cargo_id and user_id = auth.uid()
    )
  )
  with check (
    auth.uid() = user_id and exists (
      select 1 from public.cargos
      where id = cargo_impacts.cargo_id and user_id = auth.uid()
    )
  );

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, name, company, phone)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'name', split_part(new.email, '@', 1)),
    new.raw_user_meta_data ->> 'company',
    new.raw_user_meta_data ->> 'phone'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

insert into public.profiles (id, name, company, phone)
select id,
       coalesce(raw_user_meta_data ->> 'name', split_part(email, '@', 1)),
       raw_user_meta_data ->> 'company',
       raw_user_meta_data ->> 'phone'
from auth.users
on conflict (id) do nothing;

create or replace function public.refresh_cargo_metrics()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  target_cargo_id uuid;
begin
  if tg_op = 'DELETE' then
    target_cargo_id := old.cargo_id;
  else
    target_cargo_id := new.cargo_id;
  end if;

  update public.cargos
  set movement_count = (select count(*) from public.cargo_movements where cargo_id = target_cargo_id),
      impact_count = (select count(*) from public.cargo_impacts where cargo_id = target_cargo_id),
      max_impact_g = coalesce((select max(impact_g) from public.cargo_impacts where cargo_id = target_cargo_id), 0),
      updated_at = now()
  where id = target_cargo_id;

  if tg_op = 'UPDATE' and old.cargo_id is distinct from new.cargo_id then
    update public.cargos
    set movement_count = (select count(*) from public.cargo_movements where cargo_id = old.cargo_id),
        impact_count = (select count(*) from public.cargo_impacts where cargo_id = old.cargo_id),
        max_impact_g = coalesce((select max(impact_g) from public.cargo_impacts where cargo_id = old.cargo_id), 0),
        updated_at = now()
    where id = old.cargo_id;
  end if;

  if tg_op = 'DELETE' then return old; end if;
  return new;
end;
$$;

drop trigger if exists cargo_movement_metrics on public.cargo_movements;
create trigger cargo_movement_metrics
  after insert or update or delete on public.cargo_movements
  for each row execute function public.refresh_cargo_metrics();
drop trigger if exists cargo_impact_metrics on public.cargo_impacts;
create trigger cargo_impact_metrics
  after insert or update or delete on public.cargo_impacts
  for each row execute function public.refresh_cargo_metrics();

create index if not exists cargos_user_created_idx on public.cargos (user_id, created_at desc);
create index if not exists cargo_movements_cargo_idx on public.cargo_movements (cargo_id, recorded_at desc);
create index if not exists cargo_impacts_cargo_idx on public.cargo_impacts (cargo_id, recorded_at desc);

update public.cargos c
set movement_count = (select count(*) from public.cargo_movements m where m.cargo_id = c.id),
    impact_count = (select count(*) from public.cargo_impacts i where i.cargo_id = c.id),
    max_impact_g = coalesce(
      (select max(i.impact_g) from public.cargo_impacts i where i.cargo_id = c.id),
      0
    );
''';

  static final String cargoSeed = _buildCargoSeed();

  static String _buildCargoSeed() {
    final values = parseProvidedCargoCsv().map((cargo) {
      final qrCode = cargo['qr_code'] as String;
      final name = cargo['name'] as String;
      final destination = cargo['destination'] as String;
      final category = cargo['category'] as String;
      final riskLevel = cargo['risk_level'] as String;
      final fragilityLevel = cargo['fragility_level'] as String;
      final packageType = cargo['package_type'] as String;
      final weightKg = cargo['weight_kg'] as double;
      final handlingInstructions = cargo['handling_instructions'] as String;
      final status = cargo['status'] as String;

      return '    (${_sqlLiteral(qrCode)}, '
          '${_sqlLiteral(name)}, ${_sqlLiteral(destination)}, '
          '${_sqlLiteral(category)}, ${_sqlLiteral(riskLevel)}, '
          '${_sqlLiteral(fragilityLevel)}, ${_sqlLiteral(packageType)}, '
          '$weightKg, ${_sqlLiteral(handlingInstructions)}, '
          '${_sqlLiteral(status)}, now())';
    }).join(',\n');

    return r'''
DO $$
DECLARE
  target_user_count bigint;
  expected_rows bigint;
  affected_rows bigint;
BEGIN
  SELECT count(*) INTO target_user_count
  FROM auth.users
  WHERE deleted_at IS NULL;

  IF target_user_count = 0 THEN
    RAISE EXCEPTION 'Nenhuma conta ativa encontrada no Supabase.';
  END IF;

  expected_rows := target_user_count * 51;

  INSERT INTO public.cargos (
    user_id, qr_code, name, destination, category, risk_level,
    fragility_level, package_type, weight_kg, handling_instructions,
    status, updated_at
  )
  SELECT auth_user.id, provided.qr_code, provided.name,
         provided.destination, provided.category, provided.risk_level,
         provided.fragility_level, provided.package_type, provided.weight_kg,
         provided.handling_instructions, provided.status, provided.updated_at
  FROM auth.users AS auth_user
  CROSS JOIN (
    VALUES
''' +
        values +
        r'''
  ) AS provided (
    qr_code, name, destination, category, risk_level, fragility_level,
    package_type, weight_kg, handling_instructions, status, updated_at
  )
  WHERE auth_user.deleted_at IS NULL
  ON CONFLICT (user_id, qr_code) DO UPDATE SET
    name = EXCLUDED.name,
    destination = EXCLUDED.destination,
    category = EXCLUDED.category,
    risk_level = EXCLUDED.risk_level,
    fragility_level = EXCLUDED.fragility_level,
    package_type = EXCLUDED.package_type,
    weight_kg = EXCLUDED.weight_kg,
    handling_instructions = EXCLUDED.handling_instructions,
    status = EXCLUDED.status,
    updated_at = EXCLUDED.updated_at;

  GET DIAGNOSTICS affected_rows = ROW_COUNT;
  IF affected_rows <> expected_rows THEN
    RAISE EXCEPTION 'Esperadas % cargas; foram processadas %.',
      expected_rows, affected_rows;
  END IF;
  RAISE NOTICE '51 cargas inseridas ou atualizadas para % conta(s).',
    target_user_count;
END $$;
''';
  }

  static String _sqlLiteral(String value) =>
      "'${value.replaceAll("'", "''")}'";

  static List<Map<String, String>> get all => [
        {'title': 'Schema completo do LoadSecure', 'sql': schema},
        {'title': 'Importar 51 cargas para todas as contas', 'sql': cargoSeed},
      ];
}
