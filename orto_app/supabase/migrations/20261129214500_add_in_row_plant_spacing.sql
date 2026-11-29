do $registration$
declare
  centimetre public.measurement_units%rowtype;
  spacing_parameter public.agronomic_parameters%rowtype;
begin
  insert into public.measurement_units (
    code, name, symbol, quantity_kind, to_base_factor, to_base_offset
  )
  values ('CM', 'Centimetro', 'cm', 'LENGTH', 0.01, 0)
  on conflict (code) do nothing;

  select * into strict centimetre
  from public.measurement_units
  where code = 'CM'
  for share;

  if not centimetre.is_active
     or centimetre.quantity_kind <> 'LENGTH'
     or centimetre.to_base_factor <> 0.01
     or centimetre.to_base_offset <> 0 then
    raise exception 'Unit CM has incompatible semantics';
  end if;

  insert into public.agronomic_parameters (
    code, name, description, value_schema, knowledge_scope,
    quantity_kind, canonical_unit_id, allows_production_context
  )
  values (
    'IN_ROW_PLANT_SPACING', 'Distanza tra piante sulla fila',
    'Distanza raccomandata tra due piante sulla stessa fila, espressa in centimetri.',
    'NUMERIC_SCALAR', 'CONTEXTUAL', centimetre.quantity_kind, centimetre.id, true
  )
  on conflict (code) do nothing;

  select * into strict spacing_parameter
  from public.agronomic_parameters
  where code = 'IN_ROW_PLANT_SPACING'
  for share;

  if not spacing_parameter.is_active
     or spacing_parameter.value_schema <> 'NUMERIC_SCALAR'
     or spacing_parameter.knowledge_scope <> 'CONTEXTUAL'
     or spacing_parameter.canonical_unit_id is distinct from centimetre.id
     or not spacing_parameter.allows_crop
     or spacing_parameter.allows_cultivar
     or not spacing_parameter.allows_production_context
     or spacing_parameter.allows_protection_context
     or spacing_parameter.allows_training_context
     or spacing_parameter.allows_harvest_purpose then
    raise exception 'Parameter IN_ROW_PLANT_SPACING has incompatible semantics';
  end if;

  -- The publication RPC stores the value converted to the canonical unit.
  execute format(
    'alter table public.agronomic_assertions
       add constraint agronomic_assertions_in_row_plant_spacing_check
       check (
         parameter_id <> %L::uuid or kind <> ''VALUE'' or (
           numeric_value is not null
           and numeric_value > 0
           and numeric_value < ''Infinity''::numeric
           and numeric_value = trunc(numeric_value)
         )
       )',
    spacing_parameter.id
  );
end;
$registration$;
