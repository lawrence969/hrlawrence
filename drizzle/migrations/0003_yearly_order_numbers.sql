CREATE OR REPLACE FUNCTION public.generate_order_number()
RETURNS trigger LANGUAGE plpgsql SET search_path TO 'public' AS $function$
DECLARE yr int; nxt int;
BEGIN
  IF NEW.order_number IS NULL OR NEW.order_number = '' THEN
    yr := EXTRACT(YEAR FROM (now() AT TIME ZONE 'America/Toronto'))::int;
    IF yr < 2027 THEN
      NEW.order_number := 'HRL-' || yr::TEXT || '-' || LPAD(nextval('public.order_number_seq')::TEXT, 4, '0');
    ELSE
      PERFORM pg_advisory_xact_lock(hashtext('order_number_' || yr::text));
      SELECT COALESCE(MAX((regexp_match(order_number, '^HRL-' || yr || '-(\d+)$'))[1]::int), 0) + 1
        INTO nxt FROM public.orders WHERE order_number LIKE 'HRL-' || yr || '-%';
      NEW.order_number := 'HRL-' || yr::TEXT || '-' || LPAD(nxt::TEXT, 4, '0');
    END IF;
  END IF;
  RETURN NEW;
END;
$function$;