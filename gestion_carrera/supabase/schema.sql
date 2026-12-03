-- Tabla de carreras
create table public.carreras (
  id bigint generated always as identity primary key,
  nombre text not null,
  num_creditos int not null check (num_creditos > 0),
  num_asignaturas int not null check (num_asignaturas > 0),
  num_semestres int not null check (num_semestres > 0),
  nivel_formacion text not null check (
    nivel_formacion in ('Técnico','Tecnólogo','Pregrado','Especialización','Maestría','Doctorado')
  ),
  titulo text not null,
  valor_semestre numeric(14,2) not null check (valor_semestre >= 0),
  universidad text not null,
  es_acreditada boolean not null default false,
  perfiles text,
  area_conocimiento text not null
);

-- Tabla de usuarios (el password lo maneja Supabase Auth)
create table public.usuarios (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null unique,
  nombre text not null,
  email text not null unique
);

-- Crear fila en usuarios automáticamente al registrarse
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.usuarios (id, username, nombre, email)
  values (
    new.id,
    new.raw_user_meta_data->>'username',
    new.raw_user_meta_data->>'nombre',
    new.email
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Seguridad (RLS)
alter table public.carreras enable row level security;
alter table public.usuarios enable row level security;

create policy "carreras: autenticados leen"
  on public.carreras for select to authenticated using (true);
create policy "carreras: autenticados insertan"
  on public.carreras for insert to authenticated with check (true);
create policy "carreras: autenticados actualizan"
  on public.carreras for update to authenticated using (true);
create policy "carreras: autenticados eliminan"
  on public.carreras for delete to authenticated using (true);

create policy "usuarios: ver el propio"
  on public.usuarios for select to authenticated using (auth.uid() = id);
create policy "usuarios: actualizar el propio"
  on public.usuarios for update to authenticated using (auth.uid() = id);

-- Devuelve el email de un username (permite login por username)
create or replace function public.email_por_username(p_username text)
returns text
language sql
security definer
set search_path = public
stable
as $$
  select email from public.usuarios where username = p_username limit 1;
$$;

grant execute on function public.email_por_username(text) to anon, authenticated;

-- ===== Fase 3: CRUD de usuarios =====

-- Ahora cualquier usuario autenticado puede ver y editar perfiles
drop policy if exists "usuarios: ver el propio" on public.usuarios;
drop policy if exists "usuarios: actualizar el propio" on public.usuarios;

create policy "usuarios: autenticados leen"
  on public.usuarios for select to authenticated using (true);

create policy "usuarios: autenticados actualizan"
  on public.usuarios for update to authenticated using (true) with check (true);

-- Elimina la cuenta de Auth (la fila de usuarios cae por cascade)
create or replace function public.eliminar_usuario(p_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null then
    raise exception 'Debes iniciar sesión';
  end if;
  if p_id = auth.uid() then
    raise exception 'No puedes eliminar tu propio usuario';
  end if;
  delete from auth.users where id = p_id;
end;
$$;

revoke all on function public.eliminar_usuario(uuid) from public, anon;
grant execute on function public.eliminar_usuario(uuid) to authenticated;