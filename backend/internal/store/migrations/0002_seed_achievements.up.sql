INSERT INTO achievements (id, name_en, name_ar, desc_en, desc_ar, icon, points, criteria) VALUES
('first_sprout',    'First Sprout',      'البرعم الأول',       'Claim your first plant.',             'أضف نبتتك الأولى.',             '🌱', 50,  '{"type":"plant_count","value":1}'),
('rain_keeper',     'Rain Keeper',       'حارس المطر',         'Complete a 7-day care streak.',       'حافظ على سلسلة عناية 7 أيام.',   '💧', 100, '{"type":"streak","value":7}'),
('green_thumb',     'Green Thumb',       'الإبهام الأخضر',     '30-day care streak.',                 'سلسلة عناية 30 يوماً.',           '🌿', 300, '{"type":"streak","value":30}'),
('family_of_three', 'Family of Three',   'عائلة النباتات',     'Own 3 plants.',                       'امتلك 3 نباتات.',                 '🪴', 150, '{"type":"plant_count","value":3}'),
('family_of_five',  'Plant Parent',      'والد النباتات',      'Own 5 plants.',                       'امتلك 5 نباتات.',                 '🌳', 300, '{"type":"plant_count","value":5}'),
('plant_whisperer', 'Plant Whisperer',   'همسات النبات',       'Connect a sensor kit.',               'أضف جهاز مستشعر لنبتتك.',         '📡', 200, '{"type":"device_connected"}'),
('level5_plant',    'Growing Strong',    'نمو قوي',            'Reach level 5 with any plant.',       'وصّل أي نبتة للمستوى 5.',          '⭐', 200, '{"type":"plant_level","value":5}'),
('level10_plant',   'Elder Plant',       'النبتة العريقة',     'Reach level 10 with any plant.',      'وصّل أي نبتة للمستوى 10.',         '🏆', 500, '{"type":"plant_level","value":10}'),
('photo_keeper',    'Memory Keeper',     'حافظ الذكريات',      'Log 10 growth photos.',               'سجّل 10 صور نمو.',                 '📸', 150, '{"type":"photo_count","value":10}'),
('first_water',     'First Sip',         'الشربة الأولى',      'Water a plant for the first time.',   'اسقِ نبتتك لأول مرة.',             '💦', 10,  '{"type":"care_action","care_type":"water","value":1}'),
('century_water',   'Century Waterer',   'مئة سقية',           'Water plants 100 times.',             'اسقِ النباتات 100 مرة.',            '🌊', 250, '{"type":"care_action","care_type":"water","value":100}'),
('repotter',        'Re-Potter',         'محب التغيير',        'Repot a plant.',                      'انقل نبتتك إلى وعاء جديد.',        '🪴', 75,  '{"type":"care_action","care_type":"repot","value":1}'),
('night_owl',       'Night Gardener',    'بستاني الليل',       'Complete a care action after midnight.','اعتنِ بنبتة بعد منتصف الليل.',  '🌙', 50,  '{"type":"time_based","hour_from":0,"hour_to":4}'),
('early_bird',      'Early Bird',        'الطائر المبكر',      'Complete a care action before 7 AM.', 'اعتنِ بنبتة قبل 7 صباحاً.',        '🌅', 50,  '{"type":"time_based","hour_from":4,"hour_to":7}'),
('gifter',          'Green Gift',        'هدية خضراء',         'Claim a gifted plant via QR.',        'احصل على نبتة هدية عبر QR.',       '🎁', 100, '{"type":"gifted_claim"}')
ON CONFLICT DO NOTHING;
