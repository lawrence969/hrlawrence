CREATE OR REPLACE FUNCTION public.generate_client_number()
RETURNS trigger LANGUAGE plpgsql SET search_path TO 'public' AS $$
DECLARE _yr int; _next int;
BEGIN
  IF NEW.client_number IS NULL OR NEW.client_number = '' THEN
    _yr := EXTRACT(YEAR FROM (now() AT TIME ZONE 'America/Toronto'))::int;
    IF _yr < 2027 THEN
      NEW.client_number := 'CL-' || LPAD(nextval('public.client_number_seq')::TEXT, 4, '0');
    ELSE
      PERFORM pg_advisory_xact_lock(hashtext('client_number_' || _yr));
      SELECT COALESCE(MAX(split_part(client_number, '-', 3)::int), 0) + 1 INTO _next
      FROM public.profiles WHERE client_number ~ ('^CL-' || _yr || '-[0-9]+$');
      NEW.client_number := 'CL-' || _yr || '-' || LPAD(_next::TEXT, 4, '0');
    END IF;
  END IF;
  RETURN NEW;
END; $$;