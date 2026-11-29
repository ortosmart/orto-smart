-- Collaudo del vincolo canonico e delle RPC. Solo su Supabase locale isolato.
-- Nessun dato persistente.
\set ON_ERROR_STOP on
begin;

create temporary table spacing_assertion_probe (
  parameter_id uuid not null,
  kind text not null,
  numeric_value numeric,
  status text not null default 'APPROVED'
);

do $test$
declare
  spacing_id uuid;
  other_id uuid;
  constraint_definition text;
  invalid_value numeric;
begin
  select p.id into strict spacing_id
  from public.agronomic_parameters p
  join public.measurement_units u on u.id = p.canonical_unit_id
  where p.code = 'IN_ROW_PLANT_SPACING'
    and p.is_active and u.is_active
    and p.value_schema = 'NUMERIC_SCALAR'
    and p.knowledge_scope = 'CONTEXTUAL'
    and p.allows_crop and not p.allows_cultivar
    and p.allows_production_context and not p.allows_protection_context
    and not p.allows_training_context and not p.allows_harvest_purpose
    and u.code = 'CM'
    and u.quantity_kind = 'LENGTH'
    and u.to_base_factor = 0.01 and u.to_base_offset = 0;

  select pg_get_constraintdef(oid) into strict constraint_definition
  from pg_constraint
  where conrelid = 'public.agronomic_assertions'::regclass
    and conname = 'agronomic_assertions_in_row_plant_spacing_check'
    and convalidated;

  execute 'alter table spacing_assertion_probe add ' || constraint_definition;

  insert into spacing_assertion_probe (parameter_id, kind, numeric_value)
  values (spacing_id, 'VALUE', 3), (spacing_id, 'NOT_APPLICABLE', null);

  foreach invalid_value in array array[
    null::numeric, 0, -1, 1.5, 'Infinity'::numeric,
    '-Infinity'::numeric, 'NaN'::numeric
  ] loop
    begin
      insert into spacing_assertion_probe (parameter_id, kind, numeric_value)
      values (spacing_id, 'VALUE', invalid_value);
      raise exception 'Invalid plant spacing accepted: %', invalid_value;
    exception when check_violation then
      null;
    end;
  end loop;

  begin
    update spacing_assertion_probe
    set status = 'SUPERSEDED'
    where parameter_id = spacing_id and kind = 'VALUE';

    insert into spacing_assertion_probe (parameter_id, kind, numeric_value)
    values (spacing_id, 'VALUE', 2.5);
    raise exception 'Invalid replacement accepted';
  exception when check_violation then
    null;
  end;

  if not exists (
    select 1 from spacing_assertion_probe
    where parameter_id = spacing_id and kind = 'VALUE'
      and numeric_value = 3 and status = 'APPROVED'
  ) then
    raise exception 'Previous approved value was not preserved';
  end if;

  other_id := gen_random_uuid();
  insert into spacing_assertion_probe (parameter_id, kind, numeric_value)
  values (other_id, 'VALUE', 1.5);
end;
$test$;

create function pg_temp.expect_status(result jsonb, expected text)
returns jsonb language plpgsql as $check$
begin
  if result->>'status' is distinct from expected then
    raise exception 'Expected %, got %', expected, result;
  end if;
  return result;
end;
$check$;

insert into auth.users (id, email)
values ('04900000-0000-4000-8000-000000214500', 'spacing-rpc-s049@example.invalid');

insert into public.catalog_authorities (
  auth_user_id, can_manage_identity, can_ingest, can_review, can_publish
)
values ('04900000-0000-4000-8000-000000214500', true, true, true, true);

insert into public.measurement_units (
  code, name, symbol, quantity_kind, to_base_factor, to_base_offset
)
values ('S049_TEST_METRE', 'Metro di prova', 'm', 'LENGTH', 1, 0);

set local role authenticated;
set local request.jwt.claim.sub = '04900000-0000-4000-8000-000000214500';

do $rpc$
declare
  parameter_id uuid;
  centimetre_unit_id uuid;
  metre_unit_id uuid;
  family_id uuid;
  genus_id uuid;
  taxon_id uuid;
  crop_id uuid;
  source_id uuid;
  document_id uuid;
  run_id uuid;
  source_revision_id uuid;
  observation_id uuid;
  candidate_id uuid;
  assertion_id uuid;
  response jsonb;
  resolved_value jsonb;
  scenario record;
begin
  select p.id, p.canonical_unit_id into strict parameter_id, centimetre_unit_id
  from public.agronomic_parameters p where p.code = 'IN_ROW_PLANT_SPACING';
  select id into strict metre_unit_id
  from public.measurement_units where code = 'S049_TEST_METRE';

  response := pg_temp.expect_status(public.create_botanical_taxon(
    null, 'FAMILY', 'Probatiaceae', null, false, null), 'created');
  family_id := (response->>'botanical_taxon_id')::uuid;
  response := pg_temp.expect_status(public.create_botanical_taxon(
    family_id, 'GENUS', 'Probatia', null, false, null), 'created');
  genus_id := (response->>'botanical_taxon_id')::uuid;

  response := pg_temp.expect_status(public.create_agronomic_source(
    'S049_SPACING_RPC', 'Fonte sintetica S049'), 'created');
  source_id := (response->>'agronomic_source_id')::uuid;
  response := pg_temp.expect_status(public.create_source_document(
    source_id, 'SPACING_RPC', 'Documento sintetico S049'), 'created');
  document_id := (response->>'source_document_id')::uuid;
  response := pg_temp.expect_status(public.start_acquisition_run(
    document_id, 'MANUAL'), 'started');
  run_id := (response->>'acquisition_run_id')::uuid;
  response := public.complete_acquisition_run(run_id, repeat('a', 64), 'text/plain');
  source_revision_id := (response->>'source_revision_id')::uuid;
  if source_revision_id is null then
    raise exception 'Acquisition failed: %', response;
  end if;

  for scenario in
    select * from (values
      (1, 'VALUE', 0.30::numeric, 'published'),
      (2, 'VALUE', 0.305::numeric, 'invalid_input'),
      (3, 'NOT_APPLICABLE', null::numeric, 'published')
    ) as cases(sequence, kind, threshold, expected_status)
    order by sequence
  loop
    if scenario.sequence <> 2 then
      response := pg_temp.expect_status(public.create_botanical_taxon(
        genus_id, 'SPECIES',
        case when scenario.sequence = 1 then 'Probatia prima' else 'Probatia secunda' end,
        null, false, null), 'created');
      taxon_id := (response->>'botanical_taxon_id')::uuid;
      response := pg_temp.expect_status(public.create_catalog_crop(
        taxon_id, 'Coltura sintetica S049 ' || scenario.sequence, null), 'created');
      crop_id := (response->>'catalog_crop_id')::uuid;
    end if;

    response := pg_temp.expect_status(public.create_agronomic_observation(
      source_revision_id, coalesce(scenario.threshold::text, 'Non applicabile'),
      observation_original_unit_text => case when scenario.threshold is not null then 'm' end,
      observation_evidence_excerpt => 'Evidenza sintetica della distanza S049'), 'created');
    observation_id := (response->>'agronomic_observation_id')::uuid;
    perform pg_temp.expect_status(public.normalize_agronomic_observation(
      observation_id, (response->>'row_version')::bigint, scenario.kind,
      parameter_id, crop_id, observation_numeric_value => scenario.threshold * 100,
      observation_unit_id => case when scenario.threshold is not null then centimetre_unit_id end
    ), 'normalized');

    if scenario.sequence = 2 then
      response := pg_temp.expect_status(public.create_replacement_candidate(
        assertion_id, scenario.kind, 'Sostituzione sintetica',
        candidate_numeric_value => scenario.threshold, candidate_unit_id => metre_unit_id
      ), 'created');
    else
      response := pg_temp.expect_status(public.create_agronomic_candidate(
        parameter_id, crop_id, scenario.kind, 'Proposta sintetica',
        candidate_numeric_value => scenario.threshold,
        candidate_unit_id => case when scenario.threshold is not null then metre_unit_id end
      ), 'created');
    end if;
    candidate_id := (response->>'agronomic_candidate_id')::uuid;
    response := pg_temp.expect_status(public.add_candidate_evidence(
      candidate_id, (response->>'row_version')::bigint, observation_id, 'SUPPORTING'
    ), 'evidence_added');
    response := pg_temp.expect_status(public.submit_agronomic_candidate(
      candidate_id, (response->>'candidate_row_version')::bigint
    ), 'submitted');
    set constraints all immediate;
    set constraints all deferred;
    response := pg_temp.expect_status(public.review_candidate_submission(
      (response->>'candidate_submission_id')::uuid,
      (response->>'candidate_row_version')::bigint, 'ACCEPT', 'Revisione sintetica'
    ), 'accepted');
    response := pg_temp.expect_status(public.publish_agronomic_candidate(
      candidate_id, (response->>'candidate_row_version')::bigint
    ), scenario.expected_status);
    set constraints all immediate;
    set constraints all deferred;

    resolved_value := public.resolve_agronomic_knowledge(
      parameter_id, crop_id, null, null, null, null, null);
    if scenario.sequence = 1 then
      assertion_id := (response->>'assertion_id')::uuid;
    end if;
    if scenario.sequence in (1, 2) then
      perform pg_temp.expect_status(resolved_value, 'RESOLVED');
      if (resolved_value->>'assertion_id')::uuid is distinct from assertion_id
         or (resolved_value->>'revision_no')::integer is distinct from 1
         or (resolved_value#>>'{value,numeric_value}')::numeric is distinct from 30
         or resolved_value#>>'{value,unit,code}' is distinct from 'CM' then
        raise exception 'Unexpected published plant spacing: %', resolved_value;
      end if;
    else
      perform pg_temp.expect_status(resolved_value, 'NOT_APPLICABLE');
      if resolved_value->>'assertion_id' is distinct from response->>'assertion_id'
         or (resolved_value->>'revision_no')::integer is distinct from 1
         or resolved_value ? 'value' then
        raise exception 'Unexpected non-applicability payload: %', resolved_value;
      end if;
    end if;
  end loop;
end;
$rpc$;

rollback;
