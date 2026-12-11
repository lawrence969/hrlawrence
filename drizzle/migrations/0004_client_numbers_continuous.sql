CREATE OR REPLACE FUNCTION public.generate_client_number()
RETURNS trigger LANGUAGE plpgsql SET search_path TO 'public' AS $function$
BEGIN
  IF NEW.client_number IS NULL OR NEW.client_number = '' THEN
    NEW.client_number := 'CL-' || LPAD(nextval('public.client_number_seq')::TEXT, 4, '0');
  END IF;
  RETURN NEW;
END; $function$;