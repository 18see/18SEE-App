-- Technical Sessions (TS-1 to TS-35) and Papers imported from total list of sessions_9-12_v1.docx

create table if not exists public.technical_sessions (
  id uuid primary key default gen_random_uuid(),
  session_code text not null unique,
  day_label text not null default '',
  session_date text not null default '',
  weekday text not null default '',
  time_slot text not null default '',
  venue text not null default '',
  theme text not null default '',
  chair text not null default '',
  sort_order integer not null default 0,
  updated_at timestamptz not null default now()
);

create table if not exists public.technical_session_papers (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.technical_sessions(id) on delete cascade,
  sl_no integer not null default 1,
  paper_id text not null default '',
  paper_title text not null default '',
  author_name text not null default '',
  author_affiliation text not null default '',
  author_mobile text not null default '',
  sort_order integer not null default 0
);

create index if not exists technical_session_papers_session_idx on public.technical_session_papers (session_id, sort_order, sl_no);

alter table public.technical_sessions enable row level security;
alter table public.technical_session_papers enable row level security;

drop policy if exists "Anyone reads technical sessions" on public.technical_sessions;
create policy "Anyone reads technical sessions" on public.technical_sessions for select to anon, authenticated using (true);
drop policy if exists "Admins manage technical sessions" on public.technical_sessions;
create policy "Admins manage technical sessions" on public.technical_sessions for all to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists "Anyone reads technical session papers" on public.technical_session_papers;
create policy "Anyone reads technical session papers" on public.technical_session_papers for select to anon, authenticated using (true);
drop policy if exists "Admins manage technical session papers" on public.technical_session_papers;
create policy "Admins manage technical session papers" on public.technical_session_papers for all to authenticated using (public.is_admin()) with check (public.is_admin());

delete from public.technical_session_papers;
delete from public.technical_sessions;

with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-1', 'Day - 1', '10-12-2026', 'Thursday', '2:30 PM – 3:30 PM', 'Conference Room', 'Soil Dynamics - 1 (TS-1)  —  Liquefaction Hazard Assessment & Site Microzonation   (6 Papers)', '', 1) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '181', 'Study of Liquefaction Potential and Liquefaction Damage Indices at site in Patiala, Punjab using SPT-N Data and Consequences: A Case Study', 'Dr. Aditya Pairhar', 'Thapar Institute of Engineering and Technology, Patiala', '9743215564', 1),
((select id from s), 2, '186', 'Evaluation of Liquefaction Susceptibility at a Kolkata Site Using DMT/SDMT', 'Dr. Kaustav Das', 'Studio Prof. Marchetti', '8910525715', 2),
((select id from s), 3, '194', 'Assessment of Differences between Various Vs- N Correlations for Prediction of Soil Liquefaction', 'Mr. Apurva Kumar Labh', 'National Institute of Technology', '9875485240', 3),
((select id from s), 4, '316', 'A Reliability-Based Machine Learning Framework for SPT-Derived Liquefaction Assessment', 'Dr. Saurav Shekhar Kar', 'Vasavi College of Engineering, Hyderabad', '9503613299', 4),
((select id from s), 5, '378', 'Assessment of Liquefaction Potential of Subsurface Soil and Finalization of type and details of Foundations of Major River Bridge - Case Study in West Bengal, India', 'Er. Avik Kumar Mandal', 'LEA Associates South Asia Pvt. Ltd.', '9650806816', 5),
((select id from s), 6, '579', 'Evaluation of Return Period-Dependent Liquefaction Susceptibility and Site Microzonation for Critical Infrastructure Using Standard Penetration Test (SPT) Data', 'Nikhil Gupta', 'Bhabha Atomic Research Centre, Mysore', '7737029727', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-2', 'Day - 1', '10-12-2026', 'Thursday', '2:30 PM – 3:30 PM', 'LR1', 'Soil Dynamics - 2 (TS-2)  —  Pile Foundations & Soil-Pile Interaction   (6 Papers)', '', 2) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '317', 'Lateral Response of Piles Under Different Loading Conditions', 'Dr. Manendra Singh', 'NIT Hamirpur', '7895208814', 1),
((select id from s), 2, '426', 'Numerical Modelling of Recovered Pile Foundation Failed in Seismic Pile Integrity Testing', 'Mr. Subodh Karamkar', 'Visvesvaraya National Institute of Technology Nagpur (VNIT)', '7566737444', 2),
((select id from s), 3, '428', 'Experimental and Numerical Investigation of Pile Load Test in Different Site Classes of India', 'Mr. Kumaar S. Salunkhe', 'Visvesvaraya National Institute of Technology (VNIT), Nagpur', '9594979390', 3),
((select id from s), 4, '435', 'Numerical Studies on the Dynamic Interaction of Machine Foundation and Adjacent Pile Foundation', 'Mr. Dinesh Gautam', 'Visvesvaraya National Institute of Technology', '9545013462', 4),
((select id from s), 5, '453', 'Seismic Soil-Pile Interaction Assessment of Long Pile in Cohesionless Soil', 'Mrs. Bidisha Borthakur', 'National Institute of Technology Nagaland', '7896360575', 5),
((select id from s), 6, '515', 'Seismic Behavior of Pile Foundations in Layered Soil Deposits', 'Mr. Pavan Kumar', 'IIT (BHU) Varanasi', '9560399234', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-3', 'Day - 1', '10-12-2026', 'Thursday', '2:30 PM – 3:30 PM', 'Reading room', 'Seismology - 1 (TS-3)  —  Engineering Seismology & Indian Seismotectonics and Seismicity   (6 Papers)', '', 3) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '540', 'Spatio-Temporal Analysis of b-value and Fractal Dimension in the Central Seismic Gap: Insights for Himalayan Earthquake Hazard', 'Arpita Biswas', 'Indian Institute of Technology Kharagpur', '', 1),
((select id from s), 2, '64', 'Preliminary Seismicity and Gutenberg–Richter b-value Constraints for the Bundelkhand Craton and Adjoining Domains, India', 'Priya Rani', 'Indian Institute of Technology, Kharagpur', '', 2),
((select id from s), 3, '134', 'Assessment of Earthquake Recurrence Parameters in Northeast India and Neighbouring region', 'Mohit Pandey', 'ICED, IIT Roorkee', '', 3),
((select id from s), 4, '480', 'Seismotectonic Investigations of the Main Frontal Thrust and Adjacent Ganga Foredeep Using Moment Tensor and Fault Plane Solutions', 'Arup Sen', 'Indian Institute of Technology Roorkee', '', 4),
((select id from s), 5, '416', 'Development of a Homogenized and Declustered Earthquake Catalogue for the Northwestern Himalayan Region within Indian subcontinent', 'Prajnadeep Karna', 'Indian Institute of Technology Guwahati', '', 5),
((select id from s), 6, '143', 'Time-Dependent Characteristics of Earthquake Recurrence in the Himalayan Seismic Source Zones', 'Brijesh Pratap', 'IIT Roorkee', '', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-4', 'Day - 1', '10-12-2026', 'Thursday', '2:30 PM – 3:30 PM', 'LR2', 'Structural Dynamics - 1 (TS-4)  —  Earthquake Response Analysis, Design & Construction   (6 Papers)', '', 4) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '217', 'Comparative Studies on Post-yield Seismic Response of Masonry Infilled RC Buildings', 'Dr. Sharadkumar Purnanand Purohit', 'Institute of Technology, Nirma University', '7874008056', 1),
((select id from s), 2, '339', 'Nonlinear Seismic–Wind Response and Collapse Assessment of a Utility-Scale Vertical-Axis Wind Turbine', 'Mr. Rohit Raj', 'IIT ISM Dhanbad', '7050542544', 2),
((select id from s), 3, '482', 'Influence of RC Bands in Random Rubble Stone Masonry Walls with Opening', 'Dr. Sonali Upadhyaya', 'Indian Institute of Technology Delhi', '7205435371', 3),
((select id from s), 4, '201', 'Effectiveness of Slit–Friction Hybrid Dampers for Seismic Control of Cable-Stayed Bridge', 'Mrs. Susmita Swain', 'Kalinga Institute of Industrial Technology (KIIT) Deemed to be University, Bhubaneswar, Odisha, India', '9439167989', 4),
((select id from s), 5, '565', 'Seismic Performance of Corroded RC Beam-Column Joints with Non-Seismic Detailing', 'Mr. Shailesh Sharma', 'Bhabha Atomic Research Centre', '7017207843', 5),
((select id from s), 6, '250', 'Numerical Study on Axial-flexural Performance of Hybrid CFDST Composite Column: Circular Outer and Square Inner Steel Tubes', 'Dr. Sharadkumar Purnanand Purohit', 'Institute of Technology, Nirma University', '7874008056', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-5', 'Day - 1', '10-12-2026', 'Thursday', '2:30 PM – 3:30 PM', 'LR3', 'Structural Dynamics - 2 (TS-5)  —  Structural Response Control   (6 Papers)', '', 5) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '157', 'Seismic Response Mitigation of Transmission Line Tower Considering Pile-Soil Interaction', 'Ms. Riku Biswas', 'Indian Institute of Engineering Science and Technology, Shibpur (IIEST)', '9875360265', 1),
((select id from s), 2, '166', 'Advances in Passive Damping Systems for Mitigating Seismic- Induced Challenges in Steel Structures: A Comparative study', 'Mr. Amudhan V', 'National Institute of Technology & Science', '7358755368', 2),
((select id from s), 3, '233', 'Seismic control of steel buildings equipped with superelastic FP isolation', 'Mr. Mohammad Yasir Mohammad Hasan Shaikh', 'IIT Patna', '8452063327', 3),
((select id from s), 4, '302', 'Influence of Near-Fault Ground-Motion Characteristics on the Effectiveness of Inter-Storey Isolation Systems', 'Mr. Narendra Ghritkaushik', 'National Institute of Technology Agartala', '9006369655', 4),
((select id from s), 5, '423', 'Development of Variable Frequency Damper for Controlling Vibration and Seismic Response of Piping', 'Dr. Binu Kumar', 'BARC & HBNI', '9969111388', 5),
((select id from s), 6, '424', 'Modelling of hysteretic behavior of U-FREI using multi-output machine learning models', 'Mr. Regunta Surya', 'Indian Institute of Technology Roorkee', '8247490604', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-6', 'Day - 1', '10-12-2026', 'Thursday', '2:30 PM – 3:30 PM', 'Jai Krishna Auditorium', 'Structural Dynamics - 3 (TS-6)  —  Earthquake Response Analysis, Design & Construction   (7 Papers)', '', 6) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '112', 'Experimental and Numerical Investigation of a One-Fourth-Scale URM Building Incorporating a Curved Masonry Wall', 'Mr. Vamsi Krishna Gali', 'Indian Institute of Technology Guwahati', '6002669675', 1),
((select id from s), 2, '141', 'Investigating the Structural and Economic Effectiveness of Non–Planar Structural Walls in Seismic Resistance of Low–Cost Housing', 'Dr. Sugandha Singh', 'CEPT University', '8394088666', 2),
((select id from s), 3, '171', 'Adequacy of Structural Wall-Based Measures in Mitigating Torsional Response of Slope-Side Buildings', 'Dr. Zimmy Singh Naorem', 'Indian Institute of Technology Ropar', '9402968037', 3),
((select id from s), 4, '266', 'Seismic analysis of a hybrid steel truss concrete beam', '', '', '', 4),
((select id from s), 5, '220', 'On Influence of Anchorage-Slip Models on the Seismic Performance of Reinforced Concrete Columns', 'Dr. Saroj Kumar Sahu', 'Indian Institute of Technology Guwahati', '8486450200', 5),
((select id from s), 6, '230', 'Numerical Investigation of Progressive Collapse Behavior of Open Ground Storey Reinforced Concrete Buildings', 'Ms. Jagriti Arora', 'Indian Institute of Technology Mandi', '7018764009', 6),
((select id from s), 7, '355', 'Influence of Slope Angle on Seismic Pounding of Hill-Slope Structure', 'Mr. Mohd Danish', 'AcSIR and CSIR CBRI', '8449529252', 7);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-7', 'Day - 1', '10-12-2026', 'Thursday', '2:30 PM – 3:30 PM', 'LR4', 'Structural Dynamics - 4 (TS-7)  —  Seismic Vulnerability, Risk & Resilience Assessment   (6 Papers)', '', 7) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '464', 'Seismic Fragility Assessment of RC-MR Frame Buildings under Two and Three-Dimensional Modelling Framework', '', '', '', 1),
((select id from s), 2, '554', 'Performance Assessment of Base Isolation System', 'Er. Shah Muneeb Ahmed Abdul Rahim', 'Prof. Ram Meghe Institute of Technology and Research, Badnera', '8451979311', 2),
((select id from s), 3, '560', 'Structural Response Assessment of Bridge Piers under Repeated Seismic Shock Sequences', 'Mr. Nouman Aijaz', 'Indian Institute of Technology Bombay', '8123243805', 3),
((select id from s), 4, '582', 'Seismic Performance of Vernacular Timber-Masonry Systems in the Indian Himalayas: A Critical Review of Structural Mechanisms, Experimental Evidence and Engineering Applications', 'Dr. Amit Goyal', 'National Institute of Technical Teachers Training and Research Chandigarh, MoE, GOI', '9417569559', 4),
((select id from s), 5, '89', 'Seismic Structural Health Monitoring in Real Time of Frame Structure Using Hybrid Sensor Based Approach Aided with AI Model', 'Mr. Chinmaya Sahoo', 'National Institute of Technology, Durgapur', '7873347706', 5),
((select id from s), 6, '359', 'A Review of Data-Driven Approaches for Interpretation of Non-Destructive Testing in Seismic Assessment', 'Dr. Hina Gupta', 'CSIR-CBRI Roorkee', '7017177473', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-8', 'Day - 1', '10-12-2026', 'Thursday', '3:30 PM – 4:30 PM', 'Conference', 'Soil Dynamics - 3 (TS-8)  —  Cyclic Soil Behaviour, Ground Vibrations & Site Characterization   (6 Papers)', '', 8) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '132', 'Energy-Dependent PPV Modelling for Delineation of Vibration-Safe Zones Near Construction Sites', 'Dr. Madhurima Sharma', 'Indian Institute of Technology Roorkee', '7980751827', 1),
((select id from s), 2, '204', 'Understanding Cyclic Softening Behaviour of Sand using Energy Dissipation Based Framework', 'Mr. Shubham Sharma', 'Indian Institute of Technology Ropar', '9999856392', 2),
((select id from s), 3, '240', 'Post-Liquefaction Recovery Mechanism of Sutlej Sand', 'Ms. Arsha Santhosh', 'Indian Institute of Technology Ropar', '9633719157', 3),
((select id from s), 4, '531', 'Man-Made Slope under the Blasting Effect: A Critical Review on Blast-Induced Ground Vibrations for Sustainable Mining and Geotechnical Consequences', 'Mr. Pallav Sarkar', 'Academy of Scientific and Innovative Research (AcSIR), Ghaziabad- 201002, India at CSIR-Central Institute of Mining and Fuel Research (CIMFR) Dhanbad', '7585925262', 4),
((select id from s), 5, '567', 'Discrete Element Analysis of a Granular Assembly Under Oedometric Cyclic Loading', 'Mr. Udathala Hanumanthu', 'National Institute of Technology Rourkela', '9703621076', 5),
((select id from s), 6, '570', 'Seismic Geotechnical Characterization of Nagpur for Earthquake-Resilient Foundation Planning', 'Mr. Shailendra Yadav', 'Visvesvaraya National Institute of Technology (VNIT), Nagpur', '8085828500', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-9', 'Day - 1', '10-12-2026', 'Thursday', '3:30 PM – 4:30 PM', 'LR1', 'Soil Dynamics - 4 (TS-9)  —  Liquefaction Evaluation, Reliquefaction & Seismic Ground Improvement   (6 Papers)', '', 9) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '189', 'Liquefaction Susceptibility and Seismic Ground Improvement in Alluvial Soils of Northeast India', '', '', '', 1),
((select id from s), 2, '237', 'Liquefaction Mitigation Beneath Grain Storage Silos Using Hybrid Ground Improvement: A CPT-Based Case History', 'Dr. Tanmay Gupta', 'Keller Ground Engineering India Private Limited', '8828231006', 2),
((select id from s), 3, '279', 'Experimental Investigation and Image Correlation on Prefabricated Vertical Drains in Mitigation Reliquefaction', '', '', '', 3),
((select id from s), 4, '395', 'Seismic Stability of Air-Filled Rubber Dams on Liquefiable Soils', 'Mr. Ishfaq Hamid', 'Indian Institute of Technology Delhi', '8082968349', 4),
((select id from s), 5, '401', 'A Machine Learning Approach for Liquefaction Evaluation Using Shear Wave Velocity in India', 'Mr. Dhananjay Tejram Rahangdale', 'VNIT Nagpur', '9404026322', 5),
((select id from s), 6, '415', 'Liquefaction Potential Assessment and Numerical Investigation of Stone Column-Reinforced Indian Sites', 'Mr. Atharva Malviya', 'Visvesvaraya National Institute of Technology (VNIT), Nagpur', '9630671308', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-10', 'Day - 1', '10-12-2026', 'Thursday', '3:30 PM – 4:30 PM', 'Reading room', 'Seismology - 2 (TS-10)  —  Seismic Hazard Assessment & Ground Motion Modelling   (6 Papers)', '', 10) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '221', 'Regional Adaptation of Global Ground Motion Models for Himalayan Seismic Hazard Assessment', 'Shikha Sharma', 'IIT Gandhinagar', '', 1),
((select id from s), 2, '133', 'Probabilistic Seismic Hazard Disaggregation and Comparison of UHS–CS for Eight Sites in Northeast India', 'C Lallawmawma', 'International Centre of Excellence for Dams', '', 2),
((select id from s), 3, '500', 'Multisegment Rupture Hazard Modelling along the Dauki Fault System, Northeastern India', 'Abhishek Kumar Pandey', 'Indian Institute of Technology Roorkee', '', 3),
((select id from s), 4, '246', 'Impact of Seismic Design Code Evolution on Bridge Fragility under Coupled Earthquake and Landslide Hazards', 'Mr. Nouman Aijaz', 'Indian Institute of Technology Bombay', '7006548749', 4),
((select id from s), 5, '140', 'Development of Region-Specific GMPE for the Himalayan Region', 'Ashim Gogoi', 'IIT Roorkee', '', 5),
((select id from s), 6, '459', 'Historical Development of Seismic Zoning Map of India: Issues and Challenges', '', '', '', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-11', 'Day - 1', '10-12-2026', 'Thursday', '3:30 PM – 4:30 PM', 'Jai Krishna auditorium', 'Structural Dynamics - 5 (TS-11)  —  Earthquake Response Analysis, Design & Construction   (7 Papers)', '', 11) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '190', 'Influence of Masonry infill walls on seismic Response of RC Buildings resting on Raft Foundation', 'Ms. Banasree Naha', 'National Institute of Technology Agartala', '9366542640', 1),
((select id from s), 2, '402', 'A Comparative Study on Seismic Performance of Frames with RCC, Full UHPC, and UHPC Beam-Column Joint Configurations', 'Ms. Fiona Alias', 'National Institute of Technology Calicut', '8075982013', 2),
((select id from s), 3, '492', 'Prediction of Performance Point of Structures Based on Energy-Balance Method', 'Mr. Meeravali Shaik', 'Indian Institute of Engineering Science and Technology, Shibpur (IIEST)', '7659868324', 3),
((select id from s), 4, '493', 'Influence of Number of Grouted Sleeve Connections on the Seismic Behavior of Rectangular Precast RC Shear Wall', 'Ms. Bhanita Deka', 'IIT Guwahati', '9401133160', 4),
((select id from s), 5, '497', 'Comparative Seismic Performance of Steel Lift Core Systems: Unbraced Frame, Braced Frame, and Steel Plate Shear Wall Configurations.', 'Prof. Prakash Shamrao Pajgade', 'Prof. Ram Meghe Institute of Technology & Research', '9765405343', 5),
((select id from s), 6, '518', 'Numerical Modelling of Masonry Structures under Seismic Actions: Idealizations, Strategies, and System Specific Behaviour', 'Ms. Neha Tasleem', 'IIIT Hyderabad', '7396765486', 6),
((select id from s), 7, '547', 'Axially-Loaded Columns under Earthquake Ground Motions', 'Dr. Mahendra Gattu', 'National Institute of Technology-Rourkela', '9894275445', 7);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-12', 'Day - 1', '10-12-2026', 'Thursday', '3:30 PM – 4:30 PM', 'LR2', 'Structural Dynamics - 6 (TS-12)  —  Seismic Safety of Bridges & Dams and Earthquake Engineering Education   (6 Papers)', '', 12) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '129', 'Enhanced framework to select intensity measure for PSDMs of RC bridges subjected to combined horizontal and vertical ground motions', 'Mr. Aditya Kumar', 'IIT Bombay', '8240508867', 1),
((select id from s), 2, '486', 'Dynamic Response of Railway Bridges under Seismic Excitation Considering Moving Train Interaction', 'Mr. Rajkumar Saha', 'IIT Guwahati', '9679805519', 2),
((select id from s), 3, '506', 'Design of Gusset Plates for Steel Truss Bridges', 'Mr. Rupam Mandal', 'IIT Roorkee', '7863958734', 3),
((select id from s), 4, '213', 'Sensitivity of Rigidity Centre Identification in Multi-Story Asymmetric Buildings to Vertical Ground Motions', 'Mr. Hayder Ali Abbas', 'IIT Madras', '8925530447', 4),
((select id from s), 5, '331', 'Estimation of Vector-Valued Intensity Measures based Fragility Function RC Wall-Frame Structures', 'Dr. Nabajit Sarkar', 'NIT Manipur', '9774446894', 5),
((select id from s), 6, '477', 'Effects of Plan Aspect Ratio and Slope Angle on the Seismic Vulnerabilities of Buildings on Hill Slopes', 'Dr. Ananda Mitra', 'IIT Mandi', '7449789004', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-13', 'Day - 1', '10-12-2026', 'Thursday', '3:30 PM – 4:30 PM', 'LR3', 'Structural Dynamics - 7 (TS-13)  —  Structural Response Control   (6 Papers)', '', 13) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '252', 'Experimental and Analytical Evaluation of a Pressure-Controlled Air Damper (PCAD) for Seismic Response Mitigation', 'Dr. Utsav Koshti', 'Institute of Technology, Nirma University', '9974766013', 1),
((select id from s), 2, '70', 'Seismic Damage and Fragility Analysis of Base-Isolated Structure Equipped with Negative Stiffness-Inerter Damper', 'Dr. Naqeeb Ul Islam', 'Shri Mata Vaishno Devi University (SMVDU)', '7006834835', 2),
((select id from s), 3, '74', 'A Discussion on Fractional and Integer Order Analysis of Base-isolated Structures', 'Mr. Abhishek Tiwari', 'Indian Institute of Technology Mandi', '7568960523', 3),
((select id from s), 4, '528', 'Seismic Performance of Multi-Tuned Mass Damper Inerter System on a MDOF Building', '', '', '', 4),
((select id from s), 5, '581', 'Dynamic Characterisation of a PID-Controlled Shake Table Using Seismic Time History', 'Mr. Hrishikesh Dubey', 'Delhi Technological University/IITR', '7895863863', 5),
((select id from s), 6, '365', 'Development and Validation of Intelligent Active Dampers for Enhanced Seismic Safety of Steel Structures', 'Dr. Utsav Koshti', 'Institute of Technology, Nirma University', '9974766013', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-14', 'Day - 1', '10-12-2026', 'Thursday', '3:30 PM – 4:30 PM', 'LR4', 'Structural Dynamics - 8 (TS-14)  —  Seismic Vulnerability, Risk & Resilience Assessment   (7 Papers)', '', 14) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '284', 'Post-earthquake Recovery Assessment of Indian Code Designed RCMRFs', 'Mr. Dharmil Baldev', 'Indian Institute of Technology Ropar', '9638693153', 1),
((select id from s), 2, '292', 'Development of a Fragility Model for High-Rise RC Buildings in Assam, North-East India', 'Dr. Mayuri Borah', 'IIT Roorkee', '8403825220', 2),
((select id from s), 3, '350', 'Seismic Collapse Performance of Non-Ductile Open-Ground Story RC Frames Retrofitted with Partial Infill RC Shear Walls', 'Abhilash Mallikarjun', 'IIT Tirupati', '9700944117', 3),
((select id from s), 4, '361', 'Influence of Masonry Infills on Seismic Performance of Corroded Low- Ductility RC Buildings', 'Mr. Athul Nath M K', 'National Institute of Technology Meghalaya', '9443000498', 4),
((select id from s), 5, '371', 'Impact of Seismic Hazard Update on the Probabilistic Risk and Economic Loss for an RC Building', 'Mr. K S Shivakumar', 'Indian Institute of Technology Madras', '9880260473', 5),
((select id from s), 6, '411', 'Implications of Ground Motion Duration and Velocity Pulses on the Seismic Fragility of Low-Ductility Steel Moment-Resisting Frames', 'Mr. Kartikay Manglesh', 'Indian Institute of Technology Mandi', '8988489001', 6),
((select id from s), 7, '452', 'Influence of SSI on Seismic Performance of RC Frame Buildings on Hill Slope - A Review', '', '', '', 7);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-15', 'Day - 2', '11-12-2026', 'Friday', '12:00 PM – 1:00 PM', 'LR1', 'Soil Dynamics - 5 (TS-15)  —  Foundations on Slopes, Skirted & Bucket Foundation Systems   (6 Papers)', '', 15) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '205', 'Behaviour of Strip Foundation with Monolithic Skirt and Unconnected Plate Resting on a Slope Subjected to Pseudostatic Loading', '', '', '', 1),
((select id from s), 2, '310', 'Assessment of V-H-M Capacity Envelopes for Shallow Foundations with Micropiles on Slopes', 'Mr. Sumit Kumar', 'IIT (ISM) Dhanbad', '8295532697', 2),
((select id from s), 3, '315', 'Seismic Performance of Combined Piled-Raft Foundation System in Multiple Locations of a Sloping Terrain', '', '', '', 3),
((select id from s), 4, '320', 'Assessment of V-H-M Capacity Curves of Batter Pile Groups in Slope: A Comparative Study with Vertical Pile Group', '', '', '', 4),
((select id from s), 5, '557', '3D Finite Element Investigation of Bucket Foundations in Clay under Static and Cyclic Loading', '', '', '', 5),
((select id from s), 6, '558', 'Bearing Capacity of Skirted Foundation under Eccentric and Inclined Loading', '', '', '', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-16', 'Day - 2', '11-12-2026', 'Friday', '12:00 PM – 1:00 PM', 'Conference room', 'Soil Dynamics - 6 (TS-16)  —  Landslide Susceptibility & Debris-Flow Hazards   (6 Papers)', '', 16) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '153', 'Assessment of Rainfall-induced Landslide Susceptibility in the Garhwal Himalayas', '', '', '', 1),
((select id from s), 2, '254', 'Preliminary Study on the Use of GPU–Optimized Material Point Method (MPM) for Geotechnical Applications', '', '', '', 2),
((select id from s), 3, '282', 'Machine-Learning Surrogate Modelling of Flow Velocity for Debris-Flow Hazard Characterization', '', '', '', 3),
((select id from s), 4, '436', 'Homogenization of Basal Topography Underlying Creeping Landmass: A Smoothed Particle Hydrodynamics Based Approach', 'Mr. Muhammed Shanshahid', 'IIT Roorkee', '9746875548', 4),
((select id from s), 5, '498', 'Dynamic Rupture Beneath a Thick Deformable Layer and its Relevance to Landslide', '', '', '', 5),
((select id from s), 6, '555', 'Earthquake-Induced Landslide Susceptibility Zonation in the Indian Himalayan Region: Challenges, Advances, and Future Directions', 'Dr. Sangeeta Sangeeta', 'University College Dublin', '7535970363', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-17', 'Day - 2', '11-12-2026', 'Friday', '12:00 PM – 1:00 PM', 'Reading room', 'Seismology - 3 (TS-17)  —  Ground Motion Simulation & Dynamic Response of Sites and Structures   (6 Papers)', '', 17) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '408', 'Pseudo-Dynamic Near-Fault Ground Motion Synthetics and Quantification of Rupture-Directivity and Fling Effects due to Mw 7.2 Uni-Lateral Strike-Slip Earthquake', 'Dil Muhammad', 'Department of Earthquake Engineering, IIT Roorkee', '', 1),
((select id from s), 2, '407', 'Physics Based Ground Motion Synthetics and Comparative Study on Azimuthal Seismic Hazard Pattern Caused by Strike-Slip and Dip-Slip Earthquakes', 'Priyanka Verma', 'IIT Roorkee', '', 2),
((select id from s), 3, '241', 'Response Assessment of Long Period Structures using Physics-Based Simulated Ground Motions', 'Varun Sharma', 'IIT Madras', '', 3),
((select id from s), 4, '219', 'Is the Effect of Subfault Size Really Mitigated in Stochastic Finite-Fault Ground-Motion Simulations?', 'Omkar', 'IIT Gandhinagar', '', 4),
((select id from s), 5, '406', 'Quantification of Impact of Ridge-City-Interaction on the seismic response of ridge and buildings', 'Sameer Malik', 'IIT Roorkee', '', 5),
((select id from s), 6, '537', 'Near Surface P–SV Wave Amplification during the Noto Peninsula Earthquake using Finite-Difference Modeling', 'Yuvraj Singh', 'Indian Institute of Technology Roorkee', '', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-18', 'Day - 2', '11-12-2026', 'Friday', '12:00 PM – 1:00 PM', 'LR3', 'Seismology - 4 (TS-18)  —  Seismic Wave Propagation, Attenuation, Site Characterization & Ground-Motion Parameters   (7 Papers)', '', 18) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '187', 'A Hybrid Framework for Rayleigh Wave Dispersion Curve Inversion Using ML', 'Dr. Tarun Naskar', 'IITM', '', 1),
((select id from s), 2, '239', 'A Semi-Analytical Framework for Interpreting DFOS Measurements in Dynamic Geotechnical Systems', 'Chakravorthy Priya', 'Indian Institute of Science', '', 2),
((select id from s), 3, '184', 'Empirical Relationships Between Macroseismic Intensity and Ground-Motion Parameters (PGV) in the Northwestern Himalaya region', 'Rajiv Kumar', 'National Center for Seismology', '', 3),
((select id from s), 4, '542', 'A Short Technical Overview on Challenges in the measurements of Fundamental Mode Surface Wave Analysis for ray-based Tomographic Inversion: Off-Great Circle Propagation and Higher Model Interference', '', '', '', 4),
((select id from s), 5, '324', 'Frequency-Dependent Seismic Wave Attenuation and Crustal Heterogeneity in the Northwest Himalaya', 'Sudhir Kumar Yadav', 'Department of Earthquake Engineering, IIT Roorkee. Uttarakhand', '', 5),
((select id from s), 6, '553', 'Seismic Site Characterization and Building Response to Ground Motion Evaluation Using Ambient Noise', 'Dr. Mudit Srivastava', 'IIT Roorkee', '', 6),
((select id from s), 7, '137', 'Site-specific approach for seismic design spectra: A case study at a site in Kerala, India', 'Ravindra Kumar Gupta', 'ICED IIT Roorkee', '', 7);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-19', 'Day - 2', '11-12-2026', 'Friday', '12:00 PM – 1:00 PM', 'Jai Krishna auditorium', 'Structural Dynamics - 9 (TS-19)  —  Structural Response Control   (7 Papers)', '', 19) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '46', 'Selection of Optimum Isolation Design (OID) for regular and irregular buildings with combination of isolation & damping', 'Ms. Agamoni Das', 'Jadavpur University, Hilti India', '8826565647', 1),
((select id from s), 2, '382', 'Rocking response of RC benchmark structure isolated using Unbonded Fiber-reinforced Elastomeric Isolators', '', '', '', 2),
((select id from s), 3, '387', 'Effect of Soil Structure Interaction on the performance of Tuned Inerter Damper by Vibration control of Bridge structures', 'Ms. Puja De', 'National Institute of Technology Agartala', '9612586294', 3),
((select id from s), 4, '450', 'Improving the Lateral Response in Infilled Frames Through Energy Dissipating Hysteretic Infill System Based on Friction and Elastomeric Resistance', 'Dr. Nidhin Surendran Pachappoyil', 'Aon Consulting Private Limited', '8527023168', 4),
((select id from s), 5, '575', 'Displacement Response of Reinforced Concrete Building with Double-Concave Frictional Base Isolation', 'Ms. Samima Yeasmin Ansari', 'IIT BHU', '8617453358', 5),
((select id from s), 6, '580', 'Effect of Pipe combinations on Cyclic behavior of New Integrated Pipe-Plate Metallic Dampers', 'Mr. Hrishikesh Dubey', 'Delhi Technological University/IITR', '7895863863', 6),
((select id from s), 7, '238', 'Seismic Analysis of a Cable Stayed Composite Bridge at Different Construction Stages', 'Er. Ishita Srivastava', 'HTSI', '7817024833', 7);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-20', 'Day - 2', '11-12-2026', 'Friday', '12:00 PM – 1:00 PM', 'LR2', 'Structural Dynamics - 10 (TS-20)  —  Seismic Vulnerability, Risk & Resilience Assessment   (7 Papers)', '', 20) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '144', 'Scenario-Based Seismic Risk Assessment of High-Rise RC Buildings in Guwahati, Assam, India', 'Dr. Mayuri Borah', 'IIT Roorkee', '8403825220', 1),
((select id from s), 2, '244', 'Earthquake-Induced Damage Assessment of Embankments Considering Railway Loading', 'Ms. Tapan Suyal', 'IIT Roorkee', '8476819415', 2),
((select id from s), 3, '245', 'Influence of Slope Effects on Damage State Thresholds and Seismic Fragility of Hillside Buildings', 'Ms. Diksha Kumari', 'Indian Institute of Technology Mandi', '9805984102', 3),
((select id from s), 4, '247', 'Integrating Climate-Driven Hydrological Variability into Seismic Fragility Analysis of Riverine Bridges', 'Mr. Mayank Gangwar', 'IIT Mandi, India', '8506966072', 4),
((select id from s), 5, '249', 'Seismic Vulnerability of Low-Ductility RC Frame Buildings in Hilly Terrain: A Regional Study from Shillong, North-East India', 'Dr. Aakash Kumar', 'National Institute of Technology Meghalaya', '8109466731', 5),
((select id from s), 6, '283', 'Learning from Tradition: Seismic Performance of Vernacular Construction in Seismically Active Regions of India', 'Dr. Sugandha Singh', 'CEPT University', '8394088666', 6),
((select id from s), 7, '399', 'Probabilistic Seismic Fragility Estimation of Nuclear Reactors Using Cloud Analysis under Far-Field and Near-Field Earthquakes', 'Ms. Sangita Behera', 'IIT Hyderabad', '9337024052', 7);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-21', 'Day - 2', '11-12-2026', 'Friday', '12:00 PM – 1:00 PM', 'LR4', 'Structural Dynamics - 11 (TS-21)  —  Earthquake Response Analysis, Design & Construction   (6 Papers)', '', 21) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '215', 'Influence of SSI and base soil characteristics on seismic performance assessment of RC buildings in hilly regions', 'Dr. Jaswant N Arlekar', 'R.S. Mandrekar & Associates', '9869456103', 1),
((select id from s), 2, '281', 'Seismic Response of Multi-Span Bridges Under Spatially Varying Ground Motions', 'Mr. Aditya Mehra', 'Indian Institute of Technology Mandi', '7807074390', 2),
((select id from s), 3, '301', 'A Fiber-Based MCFT Sectional Formulation for Nonlinear Seismic Analysis of Reinforced Concrete Member under Combined Axial, Flexure, Shear, and Torsion.', 'Mr. Rantu Swargiary', 'Indian Institute of Technology Guwahati', '8753872796', 3),
((select id from s), 4, '388', 'Influence of fling-step ground motions on the seismic response of buildings located on sloping terrain.', 'Ms. Esita Das', 'NIT Agartala', '8787359830', 4),
((select id from s), 5, '394', 'A Comprehensive Review of Experimental and Numerical Studies on Seismic Behaviour of Slender Flanged RC Structural Walls', 'Mr. Rahul Kumar', 'IIT Guwahati', '8960128691', 5),
((select id from s), 6, '568', 'Seismic Performance Assessment of Existing RC Buildings with Conventional Steel Top-Story Expansion', 'Mr. Mudavath Mothilal', 'National Institute of Technology, Warangal', '8184902334', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-22', 'Day - 3', '12-12-2026', 'Saturday', '12:00 PM – 1:00 PM', 'LR1', 'Soil Dynamics - 7 (TS-22)  —  Seismic Response of Tunnels, Pipelines & Underground Structures   (6 Papers)', '', 22) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '72', 'Response of Tunnels under Asynchronous Ground Motions in Complex Geologic Media Using Multi-Layer MDRM Framework', '', '', '', 1),
((select id from s), 2, '199', 'Estimation of Racking-Rocking Deformation in Rectangular Box Culverts by Numerical Simulations', 'Dr. Aman Srivastava', 'CSIR-Central Road Research Institute', '9891195502', 2),
((select id from s), 3, '243', 'Fragility Evaluation of Tunnel Junction in Mountainous Earthquake Prone Region', 'Mr. Shantanu Saraswat', 'Indian Institute of Technology Roorkee', '8077728053', 3),
((select id from s), 4, '261', 'Parametric Numerical Study of Tunnel Behaviour in Jointed Himalayan Rock Mass under Seismic Loading Using the Distinct Element Method', 'Mr. Ramesh Biradar Patil', 'Indian Institute of Technology Jammu', '8618215851', 4),
((select id from s), 5, '333', 'Effect of Tunnel Flexibility and Soil Density on Seismic Racking Response of Shallow Tunnel', 'Ms. Manisha Yadav', 'Indian Institute of Technology, Roorkee', '7827284128', 5),
((select id from s), 6, '357', 'Response of Buried Steel Gas Pipelines Subjected to Permanent Ground Deformation Considering Internal Pressure and Diameter Variability', '', '', '', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-23', 'Day - 3', '12-12-2026', 'Saturday', '12:00 PM – 1:00 PM', 'Conference room', 'Soil Dynamics - 8 (TS-23)  —  Seismic Performance of Earth & Concrete Gravity Dams and Slope Stability   (6 Papers)', '', 23) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '286', 'Experimental Investigation of Seismic Response of Slopes under Repeated Shaking with and without Geosynthetic Reinforcement', '', '', '', 1),
((select id from s), 2, '326', 'Integrating Deterministic and Data-Driven Approaches for Seismic Stability of Mining Slopes', '', '', '', 2),
((select id from s), 3, '431', 'Seismic Performance of Earth Dam under Mainshock-Aftershock Loading', 'Mr. Aditya Krishna Bandi', 'VNIT', '7075058743', 3),
((select id from s), 4, '447', 'Improved Zone-Based Damage State Evaluation of Concrete Gravity Dams', 'Dr. Palyam Gautham Reddy', 'Aon', '8439196286', 4),
((select id from s), 5, '536', 'Ground Motion Deconvolution Strategies for Finite Element Analysis of Dam–Foundation–Reservoir System', 'Prof. Bikram Kesharee Patra', 'IIT Roorkee', '8459800950', 5),
((select id from s), 6, '545', 'Comparative Seismic Response of Conventional Fixed-Base and Explicit Dam–Reservoir–Foundation Models for Concrete Gravity Dams', 'Mr. Ammar Fazle Abbas Vanank', 'SVNIT Surat', '7698315253', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-24', 'Day - 3', '12-12-2026', 'Saturday', '12:00 PM – 1:00 PM', 'Reading room', 'Seismology - 5 (TS-24)  —  Instrumentation, Earthquake Early Warning & AI/ML Applications   (7 Papers)', '', 24) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '174', 'Real-Time Seismic Monitoring and Magnitude Estimation for Earthquake Early Warning in the Himalayan Region of India', 'Himanshu Mittal', 'National Centre for Seismology, Ministry of Earth Sciences', '', 1),
((select id from s), 2, '51', 'Machine Learning Based Earthquake Forecasting Framework in Sumatra-Andaman Region', 'Ramya J', '', '', 2),
((select id from s), 3, '275', 'Early Classification of Earthquake and Non-Earthquake Signals Using Deep Learning Models', 'Anupa Chakraborty', 'Indian Institute of Technology Roorkee', '', 3),
((select id from s), 4, '491', 'Interfacial Slip Evolution with Causal Physics-Informed Neural Networks with Fourier Features', 'Mr. Shubhneet Sapnawat', 'IIT Roorkee', '9105546953', 4),
((select id from s), 5, '146', 'Data-Driven Classification of Landslide and Earthquake Seismic Signals Using Dimensionality Reduction and Machine Learning', 'Dr. Deepak Rawat', 'ICED, IIT Roorkee', '', 5),
((select id from s), 6, '210', 'Earthquake Magnitude Prediction in NE India using Artificial Neural Networks and Geospatial Analysis', 'Yadhisresht Harikrishnan', 'SRM Institute of Science & Technology', '', 6),
((select id from s), 7, '235', 'BhuWaivs: Design and Development of an Indigenous Wireless Strong Motion Sensor for Earthquake Engineering Applications', 'Vivek Bansal', 'ICED', '', 7);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-25', 'Day - 3', '12-12-2026', 'Saturday', '12:00 PM – 1:00 PM', 'LR2', 'Structural Dynamics - 12 (TS-25)  —  Special Materials, Structures & Systems   (6 Papers)', '', 25) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '165', 'A Numerical Investigation of Composite Plates in Coupled Structural Acoustic Systems', 'Mr. Shrijit Banerjee', 'Indian Institute of Technology, Delhi', '8902063340', 1),
((select id from s), 2, '309', 'Dynamic characteristics of liquid sloshing in a rectangular tank using SPH', 'Mr. MD Mujahid Alam', 'IIT ISM Dhanbad', '9871596439', 2),
((select id from s), 3, '523', 'Extraction and Surface Treatment of Plant-Based Natural Fibres: Implications for Structural Composite Applications in Masonry Retrofitting', 'Ms. Neha Tasleem', 'IIIT Hyderabad', '7396765486', 3),
((select id from s), 4, '524', 'From Fibre to Textile: A Process-Chain Framework for Designing Natural Fibre Reinforcements in Seismic Retrofitting of Masonry Structures', 'Mr. Rohan Vashisht', 'IIIT Hyderabad', '8950711558', 4),
((select id from s), 5, '530', 'Effect of Bracing on the Axial Performance of Cold-Formed Steel Shear Wall Panels with Sheathing', 'Mr. Ankit Chamoli', 'CSIR-Central Building Research Institute, Roorkee', '9627271920', 5),
((select id from s), 6, '562', 'Comparative Pull-Out Behaviour of Bolted and Hooked Bolted Headed Reinforcing Bars Embedded in Plain and Steel Fiber Reinforced Concrete', 'Mr. Lokesh S', 'CSIR CBRI', '9941875131', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-26', 'Day - 3', '12-12-2026', 'Saturday', '12:00 PM – 1:00 PM', 'LR3', 'Structural Dynamics - 13 (TS-26)  —  Structural Response Control   (6 Papers)', '', 26) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '87', 'Fragility-based seismic assessment of steel frames equipped with tuned mass dampers considering different mass ratios', 'Mr. Arush Kattal', 'Shri Mata Vaishno Devi University', '8491918380', 1),
((select id from s), 2, '88', 'Parametric Investigation and Seismic Fragility Assessment of Lead Rubber Bearing - Isolated Structures', 'Mr. Aarush Magotra', 'Shri Mata Vaishno Devi University, Katra', '7006968889', 2),
((select id from s), 3, '95', 'Seismic Response Mitigation of Bridge using Rubber bearing and Shape Memory AlloysRubber Bearing', 'Mr. Anil Pruthviraj Kalyani', 'C.S. Patel Institute of Technology, Charusat Gujarat India', '9825421376', 3),
((select id from s), 4, '96', 'Seismic Fragility Assessment of Steel Frames with Frictional Pendulum System', 'Ms. Annuur Fatima', 'Shri Mata Vaishno Devi University Katra', '8082045177', 4),
((select id from s), 5, '490', 'Numerical Evaluation of Scrap-Tire Barriers in Mitigating Railway-Induced Ground Vibrations in Antenna Building', '', '', '', 5),
((select id from s), 6, '120', 'Numerical Investigation of Lamb wave interaction with Notch type damage in thin Aluminum plate', 'Mrs. Richa Chauhan', 'MNNIT Allahabad', '9557929827', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-27', 'Day - 3', '12-12-2026', 'Saturday', '12:00 PM – 1:00 PM', 'LR4', 'Structural Dynamics - 14 (TS-27)  —  Applications of AI & Machine Learning in Earthquake Engineering   (6 Papers)', '', 27) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '209', 'A Real-Time Multi-Hazard Digital Twin Framework for Bridge Monitoring Under Earthquakes and Floods', 'Mr. Mrunal Samal', 'SRM Institute of Science and Technology', '9938025495', 1),
((select id from s), 2, '285', 'An Interpretable Multi-Criteria Framework for Evaluating Statistical Vibration Descriptors in Structural Health Monitoring', 'Ms. Janani Hema', 'SRM Institute of Science and Technology', '7299993989', 2),
((select id from s), 3, '294', 'A Physics-Based Digital Twin Framework for Beam Deformation Visualization Using OpenSees and Unreal Engine', '', '', '', 3),
((select id from s), 4, '296', 'Residual-Driven Sensor Placement for Seismic Buildings Using Physics-Informed Digital Twins', 'Mr. Mehul Khanna', 'SRM Institute of Science and Technology', '9310872995', 4),
((select id from s), 5, '297', 'Dynamic Earthquake Evacuation Planning using Digital Twins and Physics-Informed Neural Networks', 'Mr. Kinshuk Jain', 'SRM Institute of Science and Technology', '9501521320', 5),
((select id from s), 6, '299', 'AI Driven Detection of Seismic Design Irregularities and Earthquake Safety Compliance from Building Blueprints', 'Mr. Ronith Samdariya', 'SRM University Kattankulathur', '9342724276', 6),
((select id from s), 7, '321', 'Digital Twin-Based AI Framework for Predictive Bridge Health Assessment and Failure Analysis', 'Mr. Debjit Mandal', 'SRMIST', '9434471164', 7);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-28', 'Day - 3', '12-12-2026', 'Saturday', '12:00 PM – 1:00 PM', 'Jai Krishna auditorium', 'Structural Dynamics - 15 (TS-28)  —  Performance-Based Seismic Design & AI Applications   (6 Papers)', '', 28) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '321', 'Digital Twin-Based AI Framework for Predictive Bridge Health Assessment and Failure Analysis', 'Mr. Debjit Mandal', 'SRMIST', '9434471164', 1),
((select id from s), 2, '474', 'Uncertainty-Aware Strength Assessment of Reinforced Concrete Joints Using Ensemble Machine Learning', 'Dr. Shubham Singhal', 'International Institute of Information Technology, Hyderabad', '9917703117', 2),
((select id from s), 3, '138', 'A Fiber-Based Nonlinear Pushover Framework for Bridge Seismic Assessment with Depth-Distributed Soil–Structure Interaction', '', '', '', 3),
((select id from s), 4, '152', 'Seismic Performance Assessment of RC Infilled Frame Buildings Designed Using the Direct Displacement Based Design Approach', 'Dr. Anurag Sharma', 'OP Jindal University', '9425280427', 4),
((select id from s), 5, '484', 'Review of Macro-models for Analysis of Reinforced Concrete Shear Wall', 'Mr. Sudharma Raja Reddy Sanapureddy', 'IIT Roorkee', '6281928005', 5),
((select id from s), 6, '123', 'Full-scale In-Plane Testing of URM Wall: Influence of Vertical Load and Pre-existing Damage', 'Mr. Lalthangura Sailo', 'IIT Roorkee', '9774033356', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-29', 'Day - 3', '12-12-2026', 'Saturday', '2:30 PM – 3:30 PM', 'Conference room', 'Soil Dynamics - 9 (TS-29)  —  Seismic Performance of Retaining Walls & Reinforced Earth Structures   (6 Papers)', '', 29) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '295', 'Carbon Emissions for Different Retaining Walls Across Seismic Zones: A Comparative Study', 'Ms. Soumisree Chowdhury', 'Geoquest India Pvt. Ltd.', '7001869337', 1),
((select id from s), 2, '341', 'Influence of varying in-situ density of backfill on Geogrid Reinforced Retaining Structures under Repeated Dynamic Loading Systems', '', '', '', 2),
((select id from s), 3, '354', 'Seismic Stability Analysis of Geosynthetic-Reinforced Retaining Walls under Partially Saturated Conditions', '', '', '', 3),
((select id from s), 4, '444', 'Numerical Study of the Influence of Shear Key on the Seismic Response of Cantilever Retaining Walls', 'Ms. Akshita Sharma', 'India Institute of Technology, Mandi', '7876679870', 4),
((select id from s), 5, '462', 'Use of Skirt to Improve the Seismic Stability of Cantilever Retaining Wall in Loose Sand Overlying Dense Sand', '', '', '', 5),
((select id from s), 6, '466', 'Seismic and Static Performance of Retaining Walls in Clayey Soils: Experimental, Numerical, and Code-Based Evaluation', '', '', '', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-30', 'Day - 3', '12-12-2026', 'Saturday', '2:30 PM – 3:30 PM', 'LR1', 'Soil Dynamics - 10 (TS-30)  —  Soil-Structure Interaction of Buildings, Chimneys & Offshore Wind Turbines   (5 Papers)', '', 30) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '111', 'Seismic Response of RC Buildings under Fixed-base and Soil-structure Interaction Conditions: A Comparative Analysis', '', '', '', 1),
((select id from s), 2, '260', 'Seismic Response of Tall Reinforced Concrete Chimneys Incorporating Geosynthetic-Improved Soil-Structure Interaction', 'Mr. Govind J B', 'Mar Baselios College of Engineering and Technology (Autonomous)', '9496488884', 2),
((select id from s), 3, '290', 'Progressive Seismic Analysis of Offshore Wind Turbine Monopile Foundations Considering Soil–Pile Interaction', '', '', '', 3),
((select id from s), 4, '313', 'Assessment of V-H-M Capacity Curves of Monopile Foundations of Multi-megawatt Offshore Wind Turbines under Operational Loading at the Indian Coastal Regions', '', '', '', 4),
((select id from s), 5, '417', 'Behavior of Tall RC Chimneys Using Non-Linear Finite Element Modelling Including Soil Structure Interaction Effects', '', '', '', 5),
((select id from s), 6, '279', 'Experimental Investigation and Image Correlation on Prefabricated Vertical Drains in Mitigation Reliquefaction', '', '', '', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-31', 'Day - 3', '12-12-2026', 'Saturday', '2:30 PM – 3:30 PM', 'Reading room', 'Seismology - 6 (TS-31)  —  Landslides, Mass Movements, Seismic Risk & Disaster Management   (7 Papers)', '', 31) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '172', 'Regional Seismic Slope Stability Assessment of Northeast India Using Newmark Displacement', 'Mrs. Komal Soni', 'Indian Institute of Technology Roorkee', '8952804682', 1),
((select id from s), 2, '91', 'XGBoost-Based Avalanche Activity Prediction with Integrated Rescue Optimization for the Western Himalayas', 'Ramyapriya S', 'SRM Institute of Science and Technology', '', 2),
((select id from s), 3, '79', 'Evaluation of Automatic Detection Strategies for Mass-Movement Events: A Case Study of the 2021 Chamoli Avalanche', 'Anupa Chakraborty', 'Indian Institute of Technology Roorkee', '', 3),
((select id from s), 4, '253', 'Inclusive Earthquake Disaster Management: A Hybrid Seismic-Risk Forecasting, Intelligent Evacuation, and Accessible Progressive Web Framework', 'Nisha Vasudeva', 'Galgotias University', '', 4),
((select id from s), 5, '288', 'VIGYAAN - Vulnerability Indicator for Geospatial Yield, Alerts, and Networks', 'Nishanth Kannan', 'SRM Institute of Science and Technology', '', 5),
((select id from s), 6, '289', 'CrowdRisk - A Crowd-Powered Geospatial System for Urban Safety Risk Monitoring', 'Karthikeyan S', 'SRM KTR', '', 6),
((select id from s), 7, '337', 'Landslide Early Warning System to Enhance Landslide Preparedness: An IoT-Integrated Approach with Community Dissemination via WhatsApp', 'Gobind Ballabh Thapliyal', 'IIT Roorkee', '', 7);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-32', 'Day - 3', '12-12-2026', 'Saturday', '2:30 PM – 3:30 PM', 'Jai Krishna auditorium', 'Structural Dynamics - 16 (TS-32)  —  Seismic Evaluation & Retrofitting of Structures   (7 Papers)', '', 32) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '248', 'Effectiveness of FRP Retrofitting in Reducing Seismic Losses of Aging Bridges', 'Mr. Vivek Singh', 'IIT Mandi', '8966897229', 1),
((select id from s), 2, '383', 'Seismic Retrofitting of Deficient Reinforced Concrete Building', 'Dr. J Prakashvel', 'CSIR-SERC', '7358209954', 2),
((select id from s), 3, '489', 'Anchorage-Based Structural Rehabilitation Strategy for Masonry Structures in India', 'Er. Nitin Behl', 'IIT-Patna', '9135955571', 3),
((select id from s), 4, '517', 'Assessment for Enhanced Seismic zoning and Retrofitting of an old Structure using Concrete Jacketing with Seismostruct Software.', 'Mr. Tushar Gaur', 'Delhi Technological University', '8800743326', 4),
((select id from s), 5, '519', 'Recurring Failure Mechanisms in Masonry Structures: Evidence from Post-Earthquake Reconnaissance across the Indian Subcontinent', 'Mr. Rohan Vashisht', 'IIIT Hyderabad', '8950711558', 5),
((select id from s), 6, '529', 'Experimental and Analytical Investigation of Out-of-Plane behavior of Autoclaved Aerated Concrete (AAC) infill wall panels', '', '', '', 6),
((select id from s), 7, '564', 'Nonlinear Static Analysis of a Building with Short-Span Beams Strengthened by Concrete Jacketing', 'Dr. Vishnu T. Unni', 'IIT Tirupathi', '8111838710', 7);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-33', 'Day - 3', '12-12-2026', 'Saturday', '2:30 PM – 3:30 PM', 'LR2', 'Structural Dynamics - 17 (TS-33)  —  Seismic Testing, Non-Structural Components & Special Systems   (6 Papers)', '', 33) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '505', 'Seismic Performance of CFS-HSS Hybrid Shear Wall with Composite Sheathing', 'Mr. Thamizhinian Balasubramaniam', 'IIT Roorkee', '9994488535', 1),
((select id from s), 2, '566', 'Earthquake Safety of Electrical Equipment in Critical Facilities', 'Mr. Nagesh Babu Dudekala', 'Central Power Research Institute (CPRI)', '9533554724', 2),
((select id from s), 3, '142', 'Seismic Performance of Non-Structural Elements in Buildings: A comparative study of design guidelines', 'Mr. Akash Thakur', 'IIT Roorkee', '8219064269', 3),
((select id from s), 4, '496', 'In-Plane Behaviour of RC Frames Fitted with Prefabricated ALC Panels Using Different Connector Systems', 'Mr. Bakhtiyar Ashraf', 'IIT Patna', '8013067669', 4),
((select id from s), 5, '569', 'Numerical Simulation of CFST Stub Column with Perforation Under Axial Compression', 'Mr. Thumma Praneeth', 'CSIR CBRI', '9542233064', 5),
((select id from s), 6, '576', 'Effect of Aspect Ratio on Behaviour of Masonry Walls Built on Damp-Proof Course under Cyclic Loading', '', '', '', 6);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-34', 'Day - 3', '12-12-2026', 'Saturday', '2:30 PM – 3:30 PM', 'LR3', 'Structural Dynamics - 18 (TS-34)  —  Post-Earthquake Rehabilitation & Industrial/Nuclear Safety   (5 Papers)', '', 34) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '154', 'Seismic Study of retrofitting of Beam-Column joint using BFRP: A Review Article', 'Mr. Kumar Rishabh', 'BITS Pilani', '6005125871', 1),
((select id from s), 2, '195', 'Seismic Evaluation and Retrofitting of Deficient RC Columns Using Ferrocement Jacketing with Geometric Strengthening', 'Mohammad Abu Sadeque', 'Centre for Housing and Building Research (HBRC), Dhaka, Bangladesh', '1819220223', 2),
((select id from s), 3, '196', 'Mitigating Soft-Storey and Infill-Induced Seismic Damage in Reinforced Concrete Framed Buildings Using Lightweight Ferrocement Infill Panels', 'Mohammad Abu Sadeque', 'Centre for Housing and Building Research (HBRC), Dhaka, Bangladesh', '1819220223', 3),
((select id from s), 4, '147', 'Seismic Behaviour of Freestanding Vitrified Waste Overpacks using Multi Body Dynamics Approach', 'Mr. Sunny Brar', 'Government Polytechnic Umri Kurukshetra', '9467191295', 4),
((select id from s), 5, '481', 'Seismic Response Analysis of a Rocker-Type Stacker-Reclaimer', 'Mr. Mounik Kalyan', 'IIT Patna', '6300401561', 5);
with s as (insert into public.technical_sessions (session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order) values ('TS-35', 'Day - 3', '12-12-2026', 'Saturday', '2:30 PM – 3:30 PM', 'LR4', 'Structural Dynamics - 19 (TS-35)  —  Codal Provisions & Seismic Safety of Historical Monuments   (6 Papers)', '', 35) returning id)
insert into public.technical_session_papers (session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order) values
((select id from s), 1, '353', 'Non-Linear Seismic Analysis of Himalayan Masonry Structures', 'Dr. Hina Gupta', 'CSIR-CBRI Roorkee', '7017177473', 1),
((select id from s), 2, '430', 'Decoding the Seismic Resilience of Qutub Complex Structures: A Comparative Study of Geometry and Structural Typologies.', 'Prof. Adil Ahmad', 'Jamia Millia Islamia', '9868848864', 2),
((select id from s), 3, '82', 'Effects of Soil Flexibility on Earthquake Response of Tall Chimneys', 'Er. Arjun C R', 'TATA Consulting Engineers Bengaluru', '9916811665', 3),
((select id from s), 4, '216', 'Study of spectral matching and spectral scaling methods on seismic demand estimation of RC buildings', 'Dr. Jagajyoti Panda', 'MNIT Jaipur', '9078230183', 4),
((select id from s), 5, '234', 'Response reduction factor of large hollow circular section with opening', 'Dr. Sumantra Sengupta', 'B&S Engineering Consultants Pvt. Ltd.', '9433728977', 5),
((select id from s), 6, '373', 'Assessment of Displacement and Inter-Storey Drift in Multi-Storey Buildings Using Nonlinear Time History Analysis', 'Mr. Tejas Pramod Nagdeve', 'Visvesvaraya National Institute of Technology, Nagpur', '9049327923', 6);

insert into public.announcements (title, body, published, author_id)
select 'Technical Session Schedule (TS-1 to TS-35) Published',
       'The complete technical session schedule for Day 1, Day 2, and Day 3 (TS-1 through TS-35, 219 papers) is now available. Tap "Browse & Search Sessions" on the pinned card above to search by Paper ID, Author, Venue, or Session Code.',
       true,
       (select id from auth.users limit 1)
where not exists (select 1 from public.announcements where title = 'Technical Session Schedule (TS-1 to TS-35) Published')
  and exists (select 1 from auth.users);
