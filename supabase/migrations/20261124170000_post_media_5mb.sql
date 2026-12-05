-- Raise the post-media upload cap to 5 MB. Does not delete rows or change registrations.

update storage.buckets
set file_size_limit = 5242880
where id = 'post-media';
