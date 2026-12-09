-- Update FAQ items: remove travel/currency questions and update Wi-Fi & registration desk answers.

delete from public.faq_items
where lower(trim(question)) in (
  lower('Which currency should I carry?'),
  lower('Is there a campus pickup?'),
  lower('How do I travel from Delhi to Roorkee?'),
  lower('Which airport should I use?')
);

update public.faq_items
set answer_md = 'Collect the guest Wi-Fi details at the registration desk.'
where lower(trim(question)) in (
  lower('How do I join campus Wi-Fi?'),
  lower('How do I join campus wifi?')
);

update public.faq_items
set
  question = 'Where is the registration desk?',
  answer_md = 'The registration desk is located on the ground floor of the Department of Earthquake Engineering building.'
where lower(trim(question)) in (
  lower('Where is the kit desk?'),
  lower('Where is the registration desk?')
);
