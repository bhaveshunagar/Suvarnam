-- STEP 1: Supabase Setup (Run this in the Supabase SQL Editor)

-- 1. Create Users Table
CREATE TABLE public.users (
  id UUID REFERENCES auth.users(id) NOT NULL PRIMARY KEY,
  name TEXT,
  email TEXT UNIQUE NOT NULL,
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 2. Create Posts Table
CREATE TABLE public.posts (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  content TEXT,
  media_url TEXT,
  media_type TEXT,
  like_count INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 3. Create Likes Table
CREATE TABLE public.likes (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  post_id UUID REFERENCES public.posts(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL,
  -- Add unique constraint on (post_id, user_id) to prevent multiple likes from same user on same post
  UNIQUE(post_id, user_id)
);

-- 4. Enable Row Level Security (RLS)
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.likes ENABLE ROW LEVEL SECURITY;

-- 5. Create Policies

-- Users Policies
-- Users can view all users
CREATE POLICY "Users can view all users" ON public.users FOR SELECT USING (true);
-- Users can insert their own profile
CREATE POLICY "Users can insert their own profile" ON public.users FOR INSERT WITH CHECK (auth.uid() = id);
-- Users can update their own profile
CREATE POLICY "Users can update their own profile" ON public.users FOR UPDATE USING (auth.uid() = id);

-- Posts Policies
-- Everyone can read posts
CREATE POLICY "Everyone can read posts" ON public.posts FOR SELECT USING (true);
-- Users can create posts
CREATE POLICY "Users can create posts" ON public.posts FOR INSERT WITH CHECK (auth.uid() = user_id);
-- Users can update their own posts
CREATE POLICY "Users can update their own posts" ON public.posts FOR UPDATE USING (auth.uid() = user_id);
-- Users can delete their own posts
CREATE POLICY "Users can delete their own posts" ON public.posts FOR DELETE USING (auth.uid() = user_id);

-- Likes Policies
-- Everyone can read likes
CREATE POLICY "Everyone can read likes" ON public.likes FOR SELECT USING (true);
-- Users can insert (like) posts
CREATE POLICY "Users can insert likes" ON public.likes FOR INSERT WITH CHECK (auth.uid() = user_id);
-- Users can delete (unlike) posts
CREATE POLICY "Users can delete likes" ON public.likes FOR DELETE USING (auth.uid() = user_id);

-- 6. Optional: Trigger to insert user automatically on auth signup
-- This automatically creates a row in the public.users table when a new user signs up in auth.users
CREATE OR REPLACE FUNCTION public.handle_new_user() 
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.users (id, email, name)
  VALUES (new.id, new.email, new.raw_user_meta_data->>'display_name');
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- ============================================================
-- STEP COMMENTS: Run this in Supabase SQL Editor
-- ============================================================

-- 1. Add comment_count column to posts table
ALTER TABLE public.posts ADD COLUMN IF NOT EXISTS comment_count INTEGER DEFAULT 0;

-- 2. Create Comments Table
CREATE TABLE public.comments (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  post_id UUID REFERENCES public.posts(id) ON DELETE CASCADE NOT NULL,
  user_id UUID REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 3. Index for fast per-post comment fetching
CREATE INDEX idx_comments_post_id ON public.comments(post_id);

-- 4. Enable RLS
ALTER TABLE public.comments ENABLE ROW LEVEL SECURITY;

-- 5. RLS Policies for Comments
CREATE POLICY "Everyone can view comments" ON public.comments FOR SELECT USING (true);
CREATE POLICY "Authenticated users can post comments" ON public.comments FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can delete their own comments" ON public.comments FOR DELETE USING (auth.uid() = user_id);

-- ============================================================
-- RPC Functions for atomic comment count updates
-- Also run these in Supabase SQL Editor
-- ============================================================

CREATE OR REPLACE FUNCTION increment_comment_count(p_post_id UUID)
RETURNS VOID AS $$
  UPDATE public.posts SET comment_count = comment_count + 1 WHERE id = p_post_id;
$$ LANGUAGE SQL SECURITY DEFINER;

CREATE OR REPLACE FUNCTION decrement_comment_count(p_post_id UUID)
RETURNS VOID AS $$
  UPDATE public.posts SET comment_count = GREATEST(0, comment_count - 1) WHERE id = p_post_id;
$$ LANGUAGE SQL SECURITY DEFINER;

-- ============================================================
-- ROLE SYSTEM: Run this in Supabase SQL Editor
-- ============================================================

-- 1. Create role ENUM type
CREATE TYPE public.user_role AS ENUM ('user', 'admin', 'super_admin');

-- 2. Add role column with default 'user'
ALTER TABLE public.users
  ADD COLUMN IF NOT EXISTS role public.user_role NOT NULL DEFAULT 'user';

-- 3. Add nullable center_id (links user to a center/organization)
ALTER TABLE public.users
  ADD COLUMN IF NOT EXISTS center_id UUID DEFAULT NULL;

-- 4. Index for fast role-based queries
CREATE INDEX IF NOT EXISTS idx_users_role ON public.users(role);
CREATE INDEX IF NOT EXISTS idx_users_center_id ON public.users(center_id);

-- ============================================================
-- CENTERS & SUVARNAM INFO: Run this in Supabase SQL Editor
-- ============================================================

-- 1. Create Centers Table
CREATE TABLE public.centers (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  helper_name TEXT NOT NULL,
  center_number TEXT NOT NULL UNIQUE,
  address TEXT NOT NULL,
  city TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Note: You might want to add a foreign key constraint to users.center_id pointing to centers.id
-- ALTER TABLE public.users ADD CONSTRAINT fk_user_center FOREIGN KEY (center_id) REFERENCES public.centers(id) ON DELETE SET NULL;

-- 2. Create Suvarnam Info Table
CREATE TABLE public.suvarnam_info (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  center_id UUID REFERENCES public.centers(id) ON DELETE CASCADE,
  user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
  full_name_main TEXT NOT NULL,
  native_place TEXT NOT NULL,
  number TEXT NOT NULL,
  full_name TEXT NOT NULL,
  mother_name TEXT NOT NULL,
  whatsapp_number TEXT NOT NULL,
  dob DATE NOT NULL,
  weight NUMERIC NOT NULL,
  height NUMERIC NOT NULL,
  created_at TIMESTAMPTZ DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 3. Enable RLS (Optional but recommended)
ALTER TABLE public.centers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.suvarnam_info ENABLE ROW LEVEL SECURITY;

-- 4. Policies (Adjust as needed)
CREATE POLICY "Everyone can view centers" ON public.centers FOR SELECT USING (true);
CREATE POLICY "Super admins can manage centers" ON public.centers USING (
  (SELECT role FROM public.users WHERE id = auth.uid()) = 'super_admin'
);

CREATE POLICY "Everyone can view suvarnam_info" ON public.suvarnam_info FOR SELECT USING (true);
CREATE POLICY "Users can create suvarnam_info" ON public.suvarnam_info FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own suvarnam_info" ON public.suvarnam_info FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Admins can manage all suvarnam_info" ON public.suvarnam_info USING (
  (SELECT role FROM public.users WHERE id = auth.uid()) IN ('admin', 'super_admin')
);
