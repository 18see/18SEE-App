-- 18SEE-2026 Detailed Programme (expanded from 18SEE_expanded_schedule_and_IITR_map.pdf).
-- Splits Plenary (PL 1-12), Keynote (KL 1-9), Corporate Presentations (CP), and ISET Annual Lecture
-- into individually star-able sessions with speaker & room details in description.
-- Times are UTC (Asia/Kolkata = UTC+05:30).

delete from public.sessions;

insert into public.sessions (title, track, room, starts_at, ends_at, day_key, sort_order, published, description)
values
-- Day 00 · Wednesday, 9 December 2026
(
  'Pre-Symposium Workshop: Advances in Geotechnical Earthquake Engineering',
  'Workshop',
  'Conference Room, Dept. of Earthquake Engg., IIT Roorkee',
  timestamptz '2026-12-09 04:00:00+00',
  timestamptz '2026-12-09 06:00:00+00',
  '2026-12-09',
  10,
  true,
  'A Commemorative Workshop in Honour of Prof. Shamsher Prakash. Starts 9:30 AM onwards.'
),
(
  'Registration',
  'Ceremony',
  '',
  timestamptz '2026-12-09 09:30:00+00',
  timestamptz '2026-12-09 13:30:00+00',
  '2026-12-09',
  20,
  true,
  ''
),
(
  'Welcome Reception',
  'Ceremony',
  '',
  timestamptz '2026-12-09 12:00:00+00',
  timestamptz '2026-12-09 13:00:00+00',
  '2026-12-09',
  30,
  true,
  '5:30 PM onwards.'
),

-- Day 01 · Thursday, 10 December 2026
(
  'Registration & Breakfast',
  'Meal',
  '',
  timestamptz '2026-12-10 02:00:00+00',
  timestamptz '2026-12-10 03:30:00+00',
  '2026-12-10',
  10,
  true,
  ''
),
(
  'Inauguration',
  'Ceremony',
  'MAC Auditorium',
  timestamptz '2026-12-10 04:00:00+00',
  timestamptz '2026-12-10 05:30:00+00',
  '2026-12-10',
  20,
  true,
  ''
),
(
  'Inauguration of the Exhibition & High Tea',
  'Break',
  '',
  timestamptz '2026-12-10 05:30:00+00',
  timestamptz '2026-12-10 06:00:00+00',
  '2026-12-10',
  30,
  true,
  ''
),
(
  'PL 1 · Seismic Zonation and Design Seismic Actions in Greece According to the Revised Eurocode 8 and Implication to the Seismic Risk',
  'Plenary Session – I',
  'CBRI Auditorium',
  timestamptz '2026-12-10 06:15:00+00',
  timestamptz '2026-12-10 08:15:00+00',
  '2026-12-10',
  41,
  true,
  'Prof. Kyriazis Pitilakis, Professor Emeritus, Aristotle University of Thessaloniki, Greece'
),
(
  'PL 2 · Earthquake Safety In India: Road Map to Large Scale Retrofitting',
  'Plenary Session – I',
  'CBRI Auditorium',
  timestamptz '2026-12-10 06:15:00+00',
  timestamptz '2026-12-10 08:15:00+00',
  '2026-12-10',
  42,
  true,
  'Prof. Pradeep Ramancharla, Director, CSIR-CBRI, Roorkee, India'
),
(
  'PL 3 · Recent Advances in Energy-Based Soil Liquefaction Assessment',
  'Plenary Session – I',
  'CBRI Auditorium',
  timestamptz '2026-12-10 06:15:00+00',
  timestamptz '2026-12-10 08:15:00+00',
  '2026-12-10',
  43,
  true,
  'Prof. Robert Edward Kayen, Adjunct Professor, UC Berkeley, USA'
),
(
  'CP 1–2 · Corporate Presentations (TMEIC, MOOG)',
  'Plenary Session – I',
  'CBRI Auditorium',
  timestamptz '2026-12-10 06:15:00+00',
  timestamptz '2026-12-10 08:15:00+00',
  '2026-12-10',
  44,
  true,
  'TMEIC (10 min), MOOG (10 min)'
),
(
  'Lunch',
  'Meal',
  '',
  timestamptz '2026-12-10 08:15:00+00',
  timestamptz '2026-12-10 09:15:00+00',
  '2026-12-10',
  50,
  true,
  ''
),
(
  'Technical Sessions – I (TS 1–7)',
  'Technical',
  'Conference Room, LR1–LR4, Reading Room, Jaikrishna Hall',
  timestamptz '2026-12-10 09:15:00+00',
  timestamptz '2026-12-10 10:15:00+00',
  '2026-12-10',
  60,
  true,
  'TS 1 – Conference Room · TS 2 – LR1 · TS 3 – Reading Room · TS 4 – LR2 · TS 5 – LR3 · TS 6 – Jaikrishna Hall · TS 7 – LR4'
),
(
  'Technical Sessions – II (TS 8–14)',
  'Technical',
  'Conference Room, LR1–LR4, Reading Room, Jaikrishna Hall',
  timestamptz '2026-12-10 10:15:00+00',
  timestamptz '2026-12-10 11:15:00+00',
  '2026-12-10',
  70,
  true,
  'TS 8 – Conference Room · TS 9 – LR1 · TS 10 – Reading Room · TS 11 – Jaikrishna Hall · TS 12 – LR2 · TS 13 – LR3 · TS 14 – LR4'
),
(
  'Session Tea',
  'Break',
  '',
  timestamptz '2026-12-10 11:15:00+00',
  timestamptz '2026-12-10 11:30:00+00',
  '2026-12-10',
  80,
  true,
  ''
),
(
  'KL 1 · Seismic Performance, Vulnerability and Resilience of Bottom-Fixed and Floating Offshore Wind Turbines',
  'Keynote Session – I',
  'Conference Room',
  timestamptz '2026-12-10 11:30:00+00',
  timestamptz '2026-12-10 12:30:00+00',
  '2026-12-10',
  91,
  true,
  'Prof. Sumanta Haldar, Professor, IIT Bhubaneswar, India'
),
(
  'KL 2 · Energy-Based Predictive (EBP) Algorithm: A New Semi-Active Control Law for Abatement of Structural Response under Dynamic Base Excitation',
  'Keynote Session – I',
  'Jaikrishna Hall',
  timestamptz '2026-12-10 11:30:00+00',
  timestamptz '2026-12-10 12:30:00+00',
  '2026-12-10',
  92,
  true,
  'Prof. Vasant Matsagar, Professor, IIT Delhi, India'
),
(
  'KL 3 · Structural Health Monitoring and Machine Learning for Seismic Performance Assessment of Bridges',
  'Keynote Session – I',
  'Jaikrishna Hall',
  timestamptz '2026-12-10 11:30:00+00',
  timestamptz '2026-12-10 12:30:00+00',
  '2026-12-10',
  93,
  true,
  'Prof. Samit Ray Chaudhuri, Professor, IIT Kanpur, India'
),
(
  'Treasure Hunt',
  'Ceremony',
  '',
  timestamptz '2026-12-10 12:30:00+00',
  timestamptz '2026-12-10 13:00:00+00',
  '2026-12-10',
  100,
  true,
  ''
),
(
  'Cultural Program',
  'Ceremony',
  'MAC Auditorium',
  timestamptz '2026-12-10 13:00:00+00',
  timestamptz '2026-12-10 14:30:00+00',
  '2026-12-10',
  110,
  true,
  ''
),
(
  'Dinner',
  'Meal',
  '',
  timestamptz '2026-12-10 14:30:00+00',
  timestamptz '2026-12-10 16:30:00+00',
  '2026-12-10',
  120,
  true,
  ''
),

-- Day 02 · Friday, 11 December 2026
(
  'Registration & Breakfast',
  'Meal',
  '',
  timestamptz '2026-12-11 02:30:00+00',
  timestamptz '2026-12-11 03:15:00+00',
  '2026-12-11',
  10,
  true,
  ''
),
(
  'PL 4 · Natural and NaTech Risks: Integrated Methodology and Digital Twins for Quick Damage Evaluation and Resilience',
  'Plenary Session – II',
  'CBRI Auditorium',
  timestamptz '2026-12-11 03:30:00+00',
  timestamptz '2026-12-11 05:00:00+00',
  '2026-12-11',
  21,
  true,
  'Prof. Ahmed Mebarki, Professor, Université Gustave Eiffel, Paris, France'
),
(
  'PL 5 · Practical Considerations in Geotechnical Earthquake Engineering',
  'Plenary Session – II',
  'CBRI Auditorium',
  timestamptz '2026-12-11 03:30:00+00',
  timestamptz '2026-12-11 05:00:00+00',
  '2026-12-11',
  22,
  true,
  'Prof. Zygmunt Adam Lubkowski, Associate Director, Arup, UK'
),
(
  'CP 3–4 · Corporate Presentations (MTS, Documentary)',
  'Plenary Session – II',
  'CBRI Auditorium',
  timestamptz '2026-12-11 03:30:00+00',
  timestamptz '2026-12-11 05:00:00+00',
  '2026-12-11',
  23,
  true,
  'MTS (10 min), Documentary (10 min)'
),
(
  'Lab Visits',
  'Technical',
  '',
  timestamptz '2026-12-11 05:00:00+00',
  timestamptz '2026-12-11 05:45:00+00',
  '2026-12-11',
  30,
  true,
  ''
),
(
  'Session Tea',
  'Break',
  '',
  timestamptz '2026-12-11 05:45:00+00',
  timestamptz '2026-12-11 06:00:00+00',
  '2026-12-11',
  40,
  true,
  ''
),
(
  'KL 4 · A Probabilistic Seismic Damage Simulator for Electric Power Networks: From Seismic Hazard to Infrastructure Vulnerability',
  'Keynote Session – II',
  'Conference Room',
  timestamptz '2026-12-11 06:00:00+00',
  timestamptz '2026-12-11 06:30:00+00',
  '2026-12-11',
  51,
  true,
  'Prof. Ali Saeidi, Professor, UQAC, Canada'
),
(
  'KL 5 · Earthquake Risk in India – Challenges in Bringing Out the Revised Seismic Code after Rollback',
  'Keynote Session – II',
  'Jaikrishna Hall',
  timestamptz '2026-12-11 06:00:00+00',
  timestamptz '2026-12-11 06:30:00+00',
  '2026-12-11',
  52,
  true,
  'Shri Alok Bhowmick, MD, B&S Engineering Consultants Pvt. Ltd., India'
),
(
  'PL 6 (Online) · From Seismic Hazard Assessment to Resilient Infrastructure: Advances in Geotechnical Earthquake Engineering',
  'Keynote Session – II',
  'Committee Room',
  timestamptz '2026-12-11 06:00:00+00',
  timestamptz '2026-12-11 06:30:00+00',
  '2026-12-11',
  53,
  true,
  'Prof. T. G. Sitharam, Former Chairman, AICTE, India'
),
(
  'Technical Sessions – III (TS 15–21 & PP-1)',
  'Technical',
  'Conference Room, LR1–LR4, Reading Room, Jaikrishna Hall',
  timestamptz '2026-12-11 06:30:00+00',
  timestamptz '2026-12-11 07:30:00+00',
  '2026-12-11',
  60,
  true,
  'TS 15 – LR1 · TS 16 – Conference Room · TS 17 – Reading Room · TS 18 – LR3 · TS 19 – Jaikrishna Hall · TS 20 – LR2 · TS 21 – LR4 · Poster Presentations: PP-1'
),
(
  'Lunch',
  'Meal',
  '',
  timestamptz '2026-12-11 07:30:00+00',
  timestamptz '2026-12-11 08:30:00+00',
  '2026-12-11',
  70,
  true,
  ''
),
(
  'PL 7 · Innovative Substructures and Abutments for Accelerated Bridge Construction in Seismic Regions',
  'Plenary Session – III',
  'CBRI Auditorium',
  timestamptz '2026-12-11 08:30:00+00',
  timestamptz '2026-12-11 10:00:00+00',
  '2026-12-11',
  81,
  true,
  'Prof. Sri Sritharan, Professor, Iowa State University, USA'
),
(
  'PL 8 · Recent Advances on the Liquefaction Assessment of Gravelly Soils and Their Impact on Critical Infrastructure',
  'Plenary Session – III',
  'CBRI Auditorium',
  timestamptz '2026-12-11 08:30:00+00',
  timestamptz '2026-12-11 10:00:00+00',
  '2026-12-11',
  82,
  true,
  'Prof. Adda Athanasopoulos-Zekkos, Professor, UC Berkeley, USA'
),
(
  'PL 9 · Beyond Vs30: An Observation-Based Framework for Site Characterization and Ground-Motion Assessment',
  'Plenary Session – III',
  'CBRI Auditorium',
  timestamptz '2026-12-11 08:30:00+00',
  timestamptz '2026-12-11 10:00:00+00',
  '2026-12-11',
  83,
  true,
  'Prof. Chun-Hsiang Kuo, Associate Professor, National Central University, Taiwan'
),
(
  'Session Tea',
  'Break',
  '',
  timestamptz '2026-12-11 10:00:00+00',
  timestamptz '2026-12-11 10:15:00+00',
  '2026-12-11',
  90,
  true,
  ''
),
(
  'ISET Annual Lecture · Seismic Effects on Large Infrastructure: From Integral Bridges to Offshore Wind Turbines',
  'ISET Activities',
  'CBRI Auditorium',
  timestamptz '2026-12-11 10:15:00+00',
  timestamptz '2026-12-11 12:15:00+00',
  '2026-12-11',
  100,
  true,
  'Prof. Gopal Madabhushi, Professor, University of Cambridge, UK. Includes Award Ceremony and other ISET activities.'
),
(
  'High Tea & ISET AGM',
  'Ceremony',
  '',
  timestamptz '2026-12-11 12:15:00+00',
  timestamptz '2026-12-11 13:30:00+00',
  '2026-12-11',
  110,
  true,
  ''
),
(
  'Banquet Dinner',
  'Meal',
  '',
  timestamptz '2026-12-11 14:30:00+00',
  timestamptz '2026-12-11 16:30:00+00',
  '2026-12-11',
  120,
  true,
  ''
),

-- Day 03 · Saturday, 12 December 2026
(
  'Registration & Breakfast',
  'Meal',
  '',
  timestamptz '2026-12-12 02:30:00+00',
  timestamptz '2026-12-12 03:15:00+00',
  '2026-12-12',
  10,
  true,
  ''
),
(
  'PL 10 · Microtremor Monitoring for Detection of Possible Decay of Rock Mass and Consequent Slope Destabilization',
  'Plenary Session – IV',
  'CBRI Auditorium',
  timestamptz '2026-12-12 03:30:00+00',
  timestamptz '2026-12-12 05:40:00+00',
  '2026-12-12',
  21,
  true,
  'Prof. Ikuo Towhata, Professor Emeritus, University of Tokyo, Japan'
),
(
  'PL 11 · Seismic Discrimination of the 26 August 2026 Nepal Tibet Ice and Rock Avalanche: Lessons for Real Time Monitoring and Earthquake Engineering',
  'Plenary Session – IV',
  'CBRI Auditorium',
  timestamptz '2026-12-12 03:30:00+00',
  timestamptz '2026-12-12 05:40:00+00',
  '2026-12-12',
  22,
  true,
  'Dr. Gaddale Suresh, Director, National Centre for Seismology (NCS), MoES, India'
),
(
  'PL 12 · Seismic Hazard and Risk of India',
  'Plenary Session – IV',
  'CBRI Auditorium',
  timestamptz '2026-12-12 03:30:00+00',
  timestamptz '2026-12-12 05:40:00+00',
  '2026-12-12',
  23,
  true,
  'Prof. STG Raghukanth, Professor, IIT Madras, India'
),
(
  'CP 5–7 · Corporate Presentations (NPTEL, HEICO, Keller)',
  'Plenary Session – IV',
  'CBRI Auditorium',
  timestamptz '2026-12-12 03:30:00+00',
  timestamptz '2026-12-12 05:40:00+00',
  '2026-12-12',
  24,
  true,
  'NPTEL (10 min), HEICO (5 min), Keller (5 min)'
),
(
  'Session Tea',
  'Break',
  '',
  timestamptz '2026-12-12 05:40:00+00',
  timestamptz '2026-12-12 06:00:00+00',
  '2026-12-12',
  30,
  true,
  ''
),
(
  'KL 6 · Earthquake Early Warning in India: Basic Requirements, Recent Advances, Rapid Magnitude Estimation, and Future Prospects',
  'Keynote Session – III',
  'Conference Room',
  timestamptz '2026-12-12 06:00:00+00',
  timestamptz '2026-12-12 06:30:00+00',
  '2026-12-12',
  41,
  true,
  'Dr. Himanshu Mittal, Scientist-F, National Centre for Seismology (NCS), MoES, India'
),
(
  'KL 7 · Seismic Safety of Non-Structural Elements, Equipment and Services',
  'Keynote Session – III',
  'Jaikrishna Hall',
  timestamptz '2026-12-12 06:00:00+00',
  timestamptz '2026-12-12 06:30:00+00',
  '2026-12-12',
  42,
  true,
  'Shri Shailendra Sharma, Former Director General, CPWD, India'
),
(
  'Technical Sessions – IV (TS 22–28)',
  'Technical',
  'Conference Room, LR1–LR4, Reading Room, Jaikrishna Hall',
  timestamptz '2026-12-12 06:30:00+00',
  timestamptz '2026-12-12 07:30:00+00',
  '2026-12-12',
  50,
  true,
  'TS 22 – LR1 · TS 23 – Conference Room · TS 24 – Reading Room · TS 25 – LR2 · TS 26 – LR3 · TS 27 – LR4 · TS 28 – Jaikrishna Hall'
),
(
  'Lunch',
  'Meal',
  '',
  timestamptz '2026-12-12 07:30:00+00',
  timestamptz '2026-12-12 08:30:00+00',
  '2026-12-12',
  60,
  true,
  ''
),
(
  'KL 8 · Understanding Response of a Site from Its Location, Input Motion and Subsoil Characteristics Points of View',
  'Keynote Session – IV',
  'Conference Room',
  timestamptz '2026-12-12 08:30:00+00',
  timestamptz '2026-12-12 09:00:00+00',
  '2026-12-12',
  71,
  true,
  'Prof. Abhishek Kumar, Professor, IIT Guwahati, India'
),
(
  'KL 9 · Bandgaps or Damping? Rethinking Metamaterials for Seismic Vibration Control',
  'Keynote Session – IV',
  'Jaikrishna Hall',
  timestamptz '2026-12-12 08:30:00+00',
  timestamptz '2026-12-12 09:00:00+00',
  '2026-12-12',
  72,
  true,
  'Prof. Arnab Banerjee, Associate Professor, IIT Delhi, India'
),
(
  'Technical Sessions – V (TS 29–35)',
  'Technical',
  'Conference Room, LR1–LR4, Reading Room, Jaikrishna Hall',
  timestamptz '2026-12-12 09:00:00+00',
  timestamptz '2026-12-12 10:00:00+00',
  '2026-12-12',
  80,
  true,
  'TS 29 – Conference Room · TS 30 – LR1 · TS 31 – Reading Room · TS 32 – Jaikrishna Hall · TS 33 – LR2 · TS 34 – LR3 · TS 35 – LR4'
),
(
  'Session Tea',
  'Break',
  '',
  timestamptz '2026-12-12 10:00:00+00',
  timestamptz '2026-12-12 10:15:00+00',
  '2026-12-12',
  90,
  true,
  ''
),
(
  'Panel Discussions',
  'Ceremony',
  '',
  timestamptz '2026-12-12 10:15:00+00',
  timestamptz '2026-12-12 11:00:00+00',
  '2026-12-12',
  100,
  true,
  ''
),
(
  'Valedictory Function',
  'Ceremony',
  'CBRI Auditorium',
  timestamptz '2026-12-12 11:00:00+00',
  timestamptz '2026-12-12 11:30:00+00',
  '2026-12-12',
  110,
  true,
  ''
),
(
  'Valedictory Tea',
  'Break',
  '',
  timestamptz '2026-12-12 11:30:00+00',
  timestamptz '2026-12-12 12:00:00+00',
  '2026-12-12',
  120,
  true,
  '5:00 PM onwards.'
);
