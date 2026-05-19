-- Add wishlist table to the database
-- Run this in Supabase SQL Editor

-- Wishlist items table
CREATE TABLE IF NOT EXISTS wishlist_items (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id uuid REFERENCES users(id) ON DELETE CASCADE,
  title text NOT NULL,
  description text DEFAULT '',
  estimated_price numeric NOT NULL,
  category text NOT NULL,
  priority_level int DEFAULT 2 CHECK (priority_level IN (1, 2, 3)),
  target_date date,
  image_url text,
  is_completed boolean DEFAULT false,
  completed_at timestamptz,
  created_at timestamptz DEFAULT now()
);

-- Enable RLS on wishlist_items table
ALTER TABLE wishlist_items ENABLE ROW LEVEL SECURITY;

-- RLS policies for wishlist_items
CREATE POLICY "Users can manage own wishlist items" ON wishlist_items
  FOR ALL TO authenticated
  USING (auth.uid() = user_id);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_wishlist_items_user_id ON wishlist_items(user_id);
CREATE INDEX IF NOT EXISTS idx_wishlist_items_completed ON wishlist_items(is_completed);
CREATE INDEX IF NOT EXISTS idx_wishlist_items_priority ON wishlist_items(priority_level);
CREATE INDEX IF NOT EXISTS idx_wishlist_items_target_date ON wishlist_items(target_date);

SELECT 'Wishlist table created successfully!' as status;