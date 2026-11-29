create table private.crop_association_pairs (
  id uuid primary key default gen_random_uuid(),
  crop_id uuid not null references public.crops (id),
  associated_crop_id uuid not null references public.crops (id),
  unique (crop_id, associated_crop_id)
);

create table private.crop_association_submissions (
  id uuid primary key default gen_random_uuid(),
  pair_id uuid not null references private.crop_association_pairs (id),
  base_revision_no integer not null check (base_revision_no >= 0),
  relationship text not null check (
    relationship in ('beneficial', 'neutral', 'incompatible')
  ),
  rationale text not null check (btrim(rationale) <> ''),
  submitted_by uuid not null references auth.users (id),
  submitted_at timestamptz not null default now(),
  unique (pair_id, id)
);

create table private.crop_association_submission_evidence (
  submission_id uuid not null references private.crop_association_submissions (id),
  source_revision_id uuid not null references public.source_revisions (id),
  locator text not null check (btrim(locator) <> ''),
  primary key (submission_id, source_revision_id, locator)
);

create table private.crop_association_reviews (
  submission_id uuid primary key references private.crop_association_submissions (id),
  accepted boolean not null,
  rationale text not null check (btrim(rationale) <> ''),
  reviewed_by uuid not null references auth.users (id),
  reviewed_at timestamptz not null default now()
);

create table private.crop_association_revisions (
  id uuid primary key default gen_random_uuid(),
  pair_id uuid not null,
  submission_id uuid not null unique references private.crop_association_reviews (submission_id),
  revision_no integer not null check (revision_no > 0),
  published_by uuid not null references auth.users (id),
  published_at timestamptz not null default now(),
  superseded_at timestamptz,
  foreign key (pair_id, submission_id)
    references private.crop_association_submissions (pair_id, id),
  unique (pair_id, revision_no),
  check (superseded_at is null or superseded_at >= published_at)
);

create unique index crop_association_one_current_revision
  on private.crop_association_revisions (pair_id)
  where superseded_at is null;

revoke all on
  private.crop_association_pairs,
  private.crop_association_submissions,
  private.crop_association_submission_evidence,
  private.crop_association_reviews,
  private.crop_association_revisions
from public, anon, authenticated;

create view public.crop_association_history_read
with (security_barrier = true)
as
select
  revision.id,
  pair.crop_id,
  pair.associated_crop_id,
  revision.revision_no,
  submission.relationship,
  submission.rationale,
  revision.published_at,
  revision.superseded_at,
  (
    select jsonb_agg(
      jsonb_build_object(
        'source_revision_id', evidence.source_revision_id,
        'locator', evidence.locator
      )
      order by evidence.source_revision_id, evidence.locator
    )
    from private.crop_association_submission_evidence evidence
    where evidence.submission_id = submission.id
  ) as evidence
from private.crop_association_revisions revision
join private.crop_association_pairs pair on pair.id = revision.pair_id
join private.crop_association_submissions submission on submission.id = revision.submission_id;

create view public.crop_associations_read
with (security_barrier = true)
as
select id, crop_id, associated_crop_id, revision_no, relationship,
       rationale, published_at, evidence
from public.crop_association_history_read
where superseded_at is null;

revoke all on public.crop_association_history_read, public.crop_associations_read
from public, anon, authenticated;
grant select on public.crop_association_history_read, public.crop_associations_read
to authenticated;

create function public.submit_crop_association(
  target_crop_id uuid,
  target_associated_crop_id uuid,
  proposed_relationship text,
  submission_rationale text,
  supporting_evidence jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_pair_id uuid;
  v_submission_id uuid;
  v_base_revision_no integer;
begin
  if auth.uid() is null then
    return jsonb_build_object('status', 'unauthenticated');
  end if;
  if not private.can_ingest_catalog() then
    return jsonb_build_object('status', 'forbidden');
  end if;
  if target_crop_id is null or target_associated_crop_id is null
     or proposed_relationship is null
     or proposed_relationship not in ('beneficial', 'neutral', 'incompatible')
     or nullif(btrim(submission_rationale), '') is null
     or jsonb_typeof(supporting_evidence) is distinct from 'array' then
    return jsonb_build_object('status', 'invalid_input');
  end if;
  if jsonb_array_length(supporting_evidence) = 0 then
    return jsonb_build_object('status', 'evidence_required');
  end if;
  if exists (
    select 1
    from jsonb_array_elements(supporting_evidence) item(value)
    where jsonb_typeof(item.value) is distinct from 'object'
       or jsonb_typeof(item.value -> 'source_revision_id') is distinct from 'string'
       or jsonb_typeof(item.value -> 'locator') is distinct from 'string'
       or nullif(btrim(item.value ->> 'locator'), '') is null
  ) then
    return jsonb_build_object('status', 'invalid_evidence');
  end if;

  insert into private.crop_association_pairs (crop_id, associated_crop_id)
  values (target_crop_id, target_associated_crop_id)
  on conflict (crop_id, associated_crop_id) do nothing;

  select pair.id into strict v_pair_id
  from private.crop_association_pairs pair
  where pair.crop_id = target_crop_id
    and pair.associated_crop_id = target_associated_crop_id
  for update;

  select revision.revision_no into v_base_revision_no
  from private.crop_association_revisions revision
  where revision.pair_id = v_pair_id and revision.superseded_at is null;

  insert into private.crop_association_submissions (
    pair_id, base_revision_no, relationship, rationale, submitted_by
  )
  values (
    v_pair_id, coalesce(v_base_revision_no, 0), proposed_relationship,
    btrim(submission_rationale), auth.uid()
  )
  returning id into v_submission_id;

  insert into private.crop_association_submission_evidence (
    submission_id, source_revision_id, locator
  )
  select v_submission_id, evidence.source_revision_id, btrim(evidence.locator)
  from jsonb_to_recordset(supporting_evidence) as evidence(source_revision_id uuid, locator text)
  on conflict do nothing;

  return jsonb_build_object('status', 'submitted', 'submission_id', v_submission_id);
exception
  when foreign_key_violation or invalid_text_representation then
    return jsonb_build_object('status', 'invalid_reference');
end;
$function$;

create function public.get_crop_association_submission(target_submission_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $function$
declare
  v_result jsonb;
begin
  if auth.uid() is null then
    return jsonb_build_object('status', 'unauthenticated');
  end if;
  if not (private.can_review_catalog() or private.can_publish_catalog()) then
    return jsonb_build_object('status', 'forbidden');
  end if;

  select jsonb_build_object(
    'status', 'ok',
    'submission_id', submission.id,
    'crop_id', pair.crop_id,
    'associated_crop_id', pair.associated_crop_id,
    'base_revision_no', submission.base_revision_no,
    'relationship', submission.relationship,
    'rationale', submission.rationale,
    'submitted_at', submission.submitted_at,
    'accepted', review.accepted,
    'review_rationale', review.rationale,
    'evidence', (
      select jsonb_agg(
        jsonb_build_object(
          'source_revision_id', evidence.source_revision_id,
          'locator', evidence.locator
        )
        order by evidence.source_revision_id, evidence.locator
      )
      from private.crop_association_submission_evidence evidence
      where evidence.submission_id = submission.id
    )
  ) into v_result
  from private.crop_association_submissions submission
  join private.crop_association_pairs pair on pair.id = submission.pair_id
  left join private.crop_association_reviews review on review.submission_id = submission.id
  where submission.id = target_submission_id;

  return coalesce(v_result, jsonb_build_object('status', 'not_found'));
end;
$function$;

create function public.review_crop_association(
  target_submission_id uuid,
  accept_submission boolean,
  review_rationale text
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if auth.uid() is null then
    return jsonb_build_object('status', 'unauthenticated');
  end if;
  if not private.can_review_catalog() then
    return jsonb_build_object('status', 'forbidden');
  end if;
  if target_submission_id is null or accept_submission is null
     or nullif(btrim(review_rationale), '') is null then
    return jsonb_build_object('status', 'invalid_input');
  end if;
  if not exists (
    select 1 from private.crop_association_submissions submission
    where submission.id = target_submission_id
  ) then
    return jsonb_build_object('status', 'not_found');
  end if;

  insert into private.crop_association_reviews (
    submission_id, accepted, rationale, reviewed_by
  )
  values (target_submission_id, accept_submission, btrim(review_rationale), auth.uid())
  on conflict (submission_id) do nothing;
  if not found then
    return jsonb_build_object('status', 'already_reviewed');
  end if;

  return jsonb_build_object(
    'status', case when accept_submission then 'accepted' else 'rejected' end,
    'submission_id', target_submission_id
  );
end;
$function$;

create function public.publish_crop_association(target_submission_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_submission private.crop_association_submissions%rowtype;
  v_current private.crop_association_revisions%rowtype;
  v_revision private.crop_association_revisions%rowtype;
  v_published_at timestamptz;
begin
  if auth.uid() is null then
    return jsonb_build_object('status', 'unauthenticated');
  end if;
  if not private.can_publish_catalog() then
    return jsonb_build_object('status', 'forbidden');
  end if;

  select submission.* into v_submission
  from private.crop_association_submissions submission
  where submission.id = target_submission_id;
  if not found then
    return jsonb_build_object('status', 'not_found');
  end if;

  perform 1 from private.crop_association_pairs pair
  where pair.id = v_submission.pair_id
  for update;

  select revision.* into v_revision
  from private.crop_association_revisions revision
  where revision.submission_id = v_submission.id;
  if found then
    return jsonb_build_object(
      'status', 'already_published', 'revision_id', v_revision.id,
      'revision_no', v_revision.revision_no
    );
  end if;

  if not exists (
    select 1 from private.crop_association_reviews review
    where review.submission_id = v_submission.id and review.accepted
  ) then
    return jsonb_build_object('status', 'not_approved');
  end if;

  select revision.* into v_current
  from private.crop_association_revisions revision
  where revision.pair_id = v_submission.pair_id and revision.superseded_at is null;
  if coalesce(v_current.revision_no, 0) <> v_submission.base_revision_no then
    return jsonb_build_object('status', 'version_conflict');
  end if;

  v_published_at := greatest(clock_timestamp(), v_current.published_at);
  update private.crop_association_revisions
  set superseded_at = v_published_at
  where id = v_current.id;

  insert into private.crop_association_revisions (
    pair_id, submission_id, revision_no, published_by, published_at
  )
  values (
    v_submission.pair_id, v_submission.id,
    v_submission.base_revision_no + 1, auth.uid(), v_published_at
  )
  returning * into v_revision;

  return jsonb_build_object(
    'status', 'published', 'revision_id', v_revision.id,
    'revision_no', v_revision.revision_no
  );
end;
$function$;

revoke all on function public.submit_crop_association(uuid, uuid, text, text, jsonb)
from public, anon, authenticated;
revoke all on function public.get_crop_association_submission(uuid)
from public, anon, authenticated;
revoke all on function public.review_crop_association(uuid, boolean, text)
from public, anon, authenticated;
revoke all on function public.publish_crop_association(uuid)
from public, anon, authenticated;

grant execute on function public.submit_crop_association(uuid, uuid, text, text, jsonb)
to authenticated;
grant execute on function public.get_crop_association_submission(uuid)
to authenticated;
grant execute on function public.review_crop_association(uuid, boolean, text)
to authenticated;
grant execute on function public.publish_crop_association(uuid)
to authenticated;
