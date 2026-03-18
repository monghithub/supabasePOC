-- Enable realtime for items table
ALTER PUBLICATION supabase_realtime ADD TABLE public.items;

-- Full replica identity needed for UPDATE/DELETE to include old record data
ALTER TABLE public.items REPLICA IDENTITY FULL;
