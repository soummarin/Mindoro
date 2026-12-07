ALTER TABLE public.tasks 
  ADD COLUMN expected_rounds INT NOT NULL DEFAULT 1,
  ADD COLUMN completed_rounds INT NOT NULL DEFAULT 0,
  ADD COLUMN color_hex TEXT;

ALTER TABLE public.pomodoro_settings
  ADD COLUMN alarm_sound TEXT NOT NULL DEFAULT 'bell';
