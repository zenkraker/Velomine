-- Demo data for the demo club. The server runs it in demo mode (VELOMINE__DEMO__ENABLED), after it has created the
-- demo accounts and their club: see DemoData.cs.
--
-- It does not create accounts: it uses the club that already exists (the one with the most members) and its
-- memberships. It adds profiles, bikes, components, goals, wellbeing, privacy settings, sharing grants, view log
-- entries, notifications, routes and club rides.
--
-- Idempotent: if any member of that club already has a bike or a ride, it does nothing.
--
-- It writes no ride: DemoRides.cs brings real rides (GoldenCheetah OpenData, see Rides/README.md) as files, and the
-- server reads those files the way it reads an upload, so every number on a demo ride comes from the product's own
-- formulas.

-- A route for the club library: a closed loop around a base point, generated (nothing is copied from a
-- real track). The line is scaled to the wanted length, then distance and climbing are measured on the points
-- themselves: great-circle distance, and climbing with a 2 m threshold.
CREATE OR REPLACE FUNCTION pg_temp.demo_seed_route(
    p_user uuid,
    p_club uuid,
    p_name text,
    p_description text,
    p_surface text,
    p_lat0 float8,
    p_lon0 float8,
    p_km float8,
    p_relief float8,
    p_hills int,
    p_points int,
    p_seed int,
    p_created_at timestamptz
) RETURNS void LANGUAGE plpgsql AS $route$
DECLARE
    v_i int;
    v_theta float8;
    v_frac float8;
    v_r float8;
    v_scale float8;
    v_raw float8 := 0;
    v_distance float8 := 0;
    v_gain float8 := 0;
    v_ref float8;
    v_step float8;
    v_lat double precision[] := array_fill(0::double precision, ARRAY[p_points]);
    v_lon double precision[] := array_fill(0::double precision, ARRAY[p_points]);
    v_ele real[] := array_fill(0::real, ARRAY[p_points]);
    v_x float8[] := array_fill(0::float8, ARRAY[p_points]);
    v_y float8[] := array_fill(0::float8, ARRAY[p_points]);
    v_route uuid := gen_random_uuid();
BEGIN
    -- A first pass on a unit loop of 1 km radius gives its length, which scales the radius to the wanted length.
    FOR v_i IN 1..p_points LOOP
        v_frac := (v_i - 1)::float8 / (p_points - 1);
        v_theta := 2 * pi() * v_frac;
        v_r := 1000 * (1 + 0.22 * sin(3 * v_theta + p_seed * 0.1) + 0.08 * cos(5 * v_theta));
        v_x[v_i] := v_r * cos(v_theta);
        v_y[v_i] := v_r * sin(v_theta);
        IF v_i > 1 THEN
            v_raw := v_raw + sqrt(power(v_x[v_i] - v_x[v_i - 1], 2) + power(v_y[v_i] - v_y[v_i - 1], 2));
        END IF;
    END LOOP;
    v_scale := p_km * 1000 / v_raw;

    FOR v_i IN 1..p_points LOOP
        v_frac := (v_i - 1)::float8 / (p_points - 1);
        v_lat[v_i] := p_lat0 + v_y[v_i] * v_scale / 111320.0;
        v_lon[v_i] := p_lon0 + v_x[v_i] * v_scale / (111320.0 * cos(radians(p_lat0)));
        v_ele[v_i] := (120 + p_relief * (sin(2 * pi() * p_hills * v_frac + 0.4)
                                        + 0.25 * sin(2 * pi() * p_hills * 3 * v_frac + 1.1)))::real;
    END LOOP;

    v_ref := v_ele[1];
    FOR v_i IN 2..p_points LOOP
        v_distance := v_distance + 2 * 6371000 * asin(sqrt(
            power(sin(radians(v_lat[v_i] - v_lat[v_i - 1]) / 2), 2)
            + cos(radians(v_lat[v_i - 1])) * cos(radians(v_lat[v_i]))
              * power(sin(radians(v_lon[v_i] - v_lon[v_i - 1]) / 2), 2)));
        v_step := v_ele[v_i] - v_ref;
        IF abs(v_step) >= 2 THEN
            IF v_step > 0 THEN v_gain := v_gain + v_step; END IF;
            v_ref := v_ele[v_i];
        END IF;
    END LOOP;

    INSERT INTO routes.routes (id, user_id, club_id, audience, name, description, surface, distance_m, climbing_m, created_at)
    VALUES (v_route, p_user, p_club, 'club', p_name, p_description, p_surface, v_distance, v_gain, p_created_at);
    INSERT INTO routes.route_lines (route_id, latitude, longitude, elevation)
    VALUES (v_route, v_lat, v_lon, v_ele);
END
$route$;

DO $seed$
DECLARE
    v_now timestamptz := current_setting('velomine.now')::timestamptz; -- the server's clock: DemoData.cs sets it
    v_today date := (v_now AT TIME ZONE 'Europe/Madrid')::date;
    v_club uuid;
    v_club_name text;
    v_coach uuid;
    v_coach_name text;
    v_road uuid;
    v_gravel uuid;
    v_template uuid;
    v_start timestamptz;
    v_offset int;
    v_road_brand text;
    v_road_model text;
    v_gravel_brand text;
    v_gravel_model text;
    m record;
    i int;
BEGIN
    -- The demo club: the one with the most members. On the hosted demo that is the only club.
    SELECT c.id, c.name INTO v_club, v_club_name
    FROM clubs.clubs c
    JOIN clubs.memberships mbr ON mbr.club_id = c.id
    GROUP BY c.id, c.name, c.created_at
    ORDER BY count(*) DESC, c.created_at
    LIMIT 1;

    IF v_club IS NULL THEN
        RAISE EXCEPTION 'No club found. Create the demo club and its members first.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM rides.rides r
        JOIN clubs.memberships mbr ON mbr.user_id = r.user_id
        WHERE mbr.club_id = v_club
    ) OR EXISTS (
        SELECT 1
        FROM bikes.bikes b
        JOIN clubs.memberships mbr ON mbr.user_id = b.user_id
        WHERE mbr.club_id = v_club
    ) THEN
        RAISE NOTICE 'Club "%" already has bikes or rides; demo seed skipped.', v_club_name;
        RETURN;
    END IF;

    RAISE NOTICE 'Seeding demo data for club "%".', v_club_name;

    CREATE TEMP TABLE demo_members ON COMMIT DROP AS
    SELECT mbr.user_id,
           row_number() OVER (ORDER BY mbr.joined_at, mbr.user_id) AS n,
           mbr.role
    FROM clubs.memberships mbr
    WHERE mbr.club_id = v_club;

    SELECT user_id INTO v_coach FROM demo_members
    ORDER BY CASE role WHEN 'owner' THEN 0 WHEN 'coach' THEN 1 ELSE 2 END, n
    LIMIT 1;
    SELECT display_name INTO v_coach_name FROM accounts.users WHERE id = v_coach;

    -- Profiles: the rides and the analytics need FTP, weight, birth year and a time zone. FTP and weight are those of the
    -- real athlete whose rides each member has (Rides/README.md): the FTP is 95 % of their best 20 minutes there.
    -- Members 4 and 5 ride without a power meter (4 with a heart-rate strap, 5 with no sensors at all), so they have
    -- no FTP to set TSS against: their load comes from heart rate and from how hard the ride felt.
    UPDATE accounts.users u
    SET ftp_w = COALESCE(u.ftp_w, CASE dm.n WHEN 1 THEN 297 WHEN 2 THEN 257 WHEN 3 THEN 197 END),
        weight_kg = COALESCE(u.weight_kg, CASE dm.n WHEN 1 THEN 80 WHEN 2 THEN 90 WHEN 3 THEN 70 WHEN 4 THEN 67 ELSE 77 END),
        birth_year = COALESCE(u.birth_year, CASE
            WHEN dm.role IN ('owner', 'coach') THEN 1982
            WHEN dm.n % 3 = 0 THEN 1993
            WHEN dm.n % 3 = 1 THEN 1988
            ELSE 1997
        END),
        time_zone = COALESCE(u.time_zone, 'Europe/Madrid'),
        wellbeing_consent_at = COALESCE(u.wellbeing_consent_at, v_now - interval '90 days'),
        wellbeing_consent_version = COALESCE(u.wellbeing_consent_version, 1)
    FROM demo_members dm
    WHERE u.id = dm.user_id;

    CREATE TEMP TABLE demo_member_bikes ON COMMIT DROP AS
    SELECT dm.n, dm.user_id, NULL::uuid AS road_bike, NULL::uuid AS gravel_bike
    FROM demo_members dm;

    FOR m IN SELECT * FROM demo_members ORDER BY n LOOP
        v_road := gen_random_uuid();
        v_gravel := gen_random_uuid();
        v_road_brand := CASE (m.n - 1) % 4 WHEN 0 THEN 'Trek' WHEN 1 THEN 'Specialized' WHEN 2 THEN 'Colnago' ELSE 'Bianchi' END;
        v_road_model := CASE (m.n - 1) % 4 WHEN 0 THEN 'Émonda SL 7' WHEN 1 THEN 'Roubaix SL8' WHEN 2 THEN 'C68' ELSE 'Infinito CV' END;
        v_gravel_brand := CASE (m.n - 1) % 4 WHEN 0 THEN 'Trek' WHEN 1 THEN 'Canyon' WHEN 2 THEN 'Bianchi' ELSE 'Giant' END;
        v_gravel_model := CASE (m.n - 1) % 4 WHEN 0 THEN 'Checkpoint SL 5' WHEN 1 THEN 'Grizl CF SL 7' WHEN 2 THEN 'Impulso Allroad' ELSE 'Revolt Advanced 2' END;

        INSERT INTO bikes.bikes (
            id, user_id, name, brand, model, kind, wheel_circumference_mm, initial_distance_m,
            purchased_on, is_default, is_active, created_at, build_spec, frame_size, model_year)
        VALUES (
            v_road, m.user_id, v_road_brand || ' ' || v_road_model, v_road_brand, v_road_model, 'road', 2155, 0,
            v_today - 500, true, true, v_now - interval '200 days', 'Ultegra Di2', '56', 2025);

        INSERT INTO bikes.bikes (
            id, user_id, name, brand, model, kind, wheel_circumference_mm, initial_distance_m,
            purchased_on, is_default, is_active, created_at, build_spec, frame_size, model_year)
        VALUES (
            v_gravel, m.user_id, v_gravel_brand || ' ' || v_gravel_model, v_gravel_brand, v_gravel_model, 'gravel', 2200, 0,
            v_today - 350, false, true, v_now - interval '180 days', 'GRX 810', 'M', 2024);

        UPDATE demo_member_bikes SET road_bike = v_road, gravel_bike = v_gravel WHERE n = m.n;

        v_template := gen_random_uuid();
        INSERT INTO bikes.bike_templates (id, user_id, name, created_at)
        VALUES (v_template, m.user_id, 'Race day', v_now - interval '40 days');
        INSERT INTO bikes.bike_template_parts (
            id, template_id, type, brand, model, mpn, expected_distance_m, is_custom)
        VALUES
            (gen_random_uuid(), v_template, 'chain', 'Shimano', 'CN-M8100', 'CN-M8100', 4000000, false),
            (gen_random_uuid(), v_template, 'cassette', 'Shimano', 'CS-R8000', 'CS-R8000', 12000000, false),
            (gen_random_uuid(), v_template, 'rear_brake_pads', 'Shimano', 'B05S-RX', 'B05S-RX', 2000000, false);
    END LOOP;

    -- Components: two current sets with a worn sealant and a soon brake fluid, plus one retired chain.
    INSERT INTO bikes.bike_components (
        id, bike_id, type, brand, model, mpn, installed_on, removed_on,
        expected_distance_m, expected_hours, expected_months, part_id, is_custom)
    SELECT gen_random_uuid(), b.bike_id, s.type, s.brand, s.model, s.mpn,
           v_today - s.installed_days, NULL, s.km * 1000.0, s.hours, s.months,
           p.id, p.id IS NULL
    FROM demo_member_bikes mb
    CROSS JOIN LATERAL (VALUES (mb.road_bike), (mb.gravel_bike)) b(bike_id)
    CROSS JOIN (VALUES
        ('chain', 'Shimano', 'CN-M8100', 'CN-M8100', 90, 4000, NULL::float8, NULL::int),
        ('cassette', 'Shimano', 'CS-R8000', 'CS-R8000', 300, 12000, NULL, NULL),
        ('front_brake_pads', 'Shimano', 'B05S-RX', 'B05S-RX', 120, 2000, NULL, NULL),
        ('rear_brake_pads', 'Shimano', 'B05S-RX', 'B05S-RX', 120, 2000, NULL, NULL),
        ('tubeless_sealant', 'Stan''s', 'Race Sealant', NULL, 120, NULL, NULL::float8, 3),
        ('brake_fluid', 'Shimano', 'Mineral Oil', NULL, 720, NULL, NULL, 24)
    ) AS s(type, brand, model, mpn, installed_days, km, hours, months)
    LEFT JOIN bikes.parts p
        ON p.status = 'active' AND p.type = s.type
       AND lower(p.brand) = lower(s.brand) AND lower(p.model) = lower(s.model);

    INSERT INTO bikes.bike_components (
        id, bike_id, type, brand, model, mpn, installed_on, removed_on,
        expected_distance_m, part_id, is_custom)
    SELECT gen_random_uuid(), mb.road_bike, 'chain', 'Shimano', 'CN-HG601', 'CN-HG601',
           v_today - 400, v_today - 100, 4000000, p.id, p.id IS NULL
    FROM demo_member_bikes mb
    LEFT JOIN bikes.parts p
        ON p.status = 'active' AND p.type = 'chain'
       AND lower(p.brand) = 'shimano' AND lower(p.model) = 'cn-hg601';

    -- FTP history: the number each member had before history was kept, then one they set by hand a month ago. The
    -- newest row is the current FTP, so the older one comes first.
    INSERT INTO accounts.ftp_history (id, user_id, watts, set_at, source, ride_id)
    SELECT gen_random_uuid(), u.id, h.watts, h.set_at, h.source, NULL
    FROM accounts.users u
    JOIN demo_members dm ON dm.user_id = u.id
    CROSS JOIN LATERAL (VALUES
        (u.ftp_w - 15, v_now - interval '120 days', 'earlier'),
        (u.ftp_w, v_now - interval '30 days', 'manual')
    ) AS h(watts, set_at, source)
    WHERE u.ftp_w IS NOT NULL;

    -- Goals. None is for the year: the rides are three months old at most, so a year's goal starts from nothing on 1 January.
    INSERT INTO analytics.goals (id, user_id, period, metric, target, created_at)
    SELECT gen_random_uuid(), dm.user_id, g.period, g.metric, g.target, v_now - interval '30 days'
    FROM demo_members dm
    CROSS JOIN LATERAL (VALUES
        ('week', 'distance', 150000.0),
        ('month', 'elevation', 3000.0),
        ('month', 'rides', 10.0)
    ) AS g(period, metric, target)
    ON CONFLICT (user_id, period, metric) DO NOTHING;

    -- Daily check-ins for the last two weeks.
    FOR m IN SELECT * FROM demo_members LOOP
        FOR i IN 0..13 LOOP
            INSERT INTO wellbeing.daily_check_ins (
                id, user_id, local_date, fatigue, soreness, mood, stress, motivation, created_at, updated_at)
            VALUES (
                gen_random_uuid(), m.user_id, v_today - i,
                1 + ((i + m.n) % 5), 1 + ((i * 2 + m.n) % 5), 1 + ((i * 3 + m.n) % 5),
                1 + ((i + 2 * m.n) % 5), 1 + ((i * 2 + 3 * m.n) % 5),
                v_now - make_interval(days => i), v_now - make_interval(days => i))
            ON CONFLICT (user_id, local_date) DO NOTHING;
        END LOOP;
    END LOOP;

    -- Privacy: a short trim at both ends, and a home zone for the first two members.
    INSERT INTO privacy.settings (
        user_id, hide_heart_rate, hide_power, hide_cadence, hide_speed, hide_elevation, hide_temperature,
        trim_start_m, trim_end_m, updated_at)
    SELECT dm.user_id, false, false, false, false, false, true, 300, 200, v_now - interval '14 days'
    FROM demo_members dm
    ON CONFLICT (user_id) DO NOTHING;

    INSERT INTO privacy.zones (id, user_id, name, latitude, longitude, radius_m, created_at)
    SELECT gen_random_uuid(), dm.user_id, 'Home', 41.995 + dm.n * 0.002, 2.800, 500, v_now - interval '60 days'
    FROM demo_members dm
    WHERE dm.n <= 2;

    -- Sharing: every member except the coach/owner shares with the club's coaches.
    INSERT INTO sharing.grants (id, member_id, club_id, data_type, audience, updated_at)
    SELECT gen_random_uuid(), dm.user_id, v_club, t.data_type, 'coaches', v_now - interval '20 days'
    FROM demo_members dm
    CROSS JOIN (VALUES ('rides'), ('analytics'), ('routes'), ('wellbeing')) AS t(data_type)
    WHERE dm.user_id <> v_coach
    ON CONFLICT (member_id, data_type) DO NOTHING;

    INSERT INTO sharing.view_log (id, member_id, club_id, viewer_id, viewer_name, what, at)
    SELECT gen_random_uuid(), dm.user_id, v_club, v_coach, v_coach_name, w.what,
           v_now - make_interval(hours => w.hours)
    FROM demo_members dm
    -- The look at a ride is DemoData.cs's, which knows the ride. The plan look is here so the "who looked" log shows it; the plan and its week the card reads are story 6's.
    CROSS JOIN (VALUES ('summary', 20), ('training', 18), ('plan', 16)) AS w(what, hours)
    WHERE dm.user_id <> v_coach;

    INSERT INTO notifications.notifications (
        id, user_id, type, subject, bike_id, component_id, created_at)
    SELECT gen_random_uuid(), b.user_id, 'part_worn',
           CASE bc.type WHEN 'tubeless_sealant' THEN 'Tubeless sealant' ELSE bc.type END || ' on ' || b.name,
           b.id, bc.id, v_now - interval '2 days'
    FROM bikes.bike_components bc
    JOIN bikes.bikes b ON b.id = bc.bike_id
    WHERE b.user_id IN (SELECT user_id FROM demo_members)
      AND bc.type = 'tubeless_sealant' AND bc.removed_on IS NULL;

    -- The club's route library: four generated loops around Girona, shared with the club by different members.
    PERFORM pg_temp.demo_seed_route(v_coach, v_club, 'Sunday road loop',
        'A steady loop on quiet roads, the club''s usual Sunday ride.', 'road',
        41.995, 2.800, 60, 70, 3, 400, 11, v_now - interval '45 days');
    PERFORM pg_temp.demo_seed_route((SELECT user_id FROM demo_members WHERE n = 2), v_club, 'Gravel hills',
        'Rolling gravel tracks through the woods.', 'gravel',
        41.945, 2.765, 40, 90, 4, 300, 23, v_now - interval '30 days');
    PERFORM pg_temp.demo_seed_route((SELECT user_id FROM demo_members WHERE n = 3), v_club, 'Climb repeats',
        'One hill, six times: a short loop for hill training.', 'mountain',
        42.015, 2.745, 25, 70, 6, 250, 37, v_now - interval '20 days');
    PERFORM pg_temp.demo_seed_route(v_coach, v_club, 'Coffee ride',
        'Easy mixed roads and paths with a stop halfway.', 'mixed',
        41.985, 2.815, 30, 40, 2, 250, 41, v_now - interval '10 days');

    -- Two upcoming club rides on those routes; the first meets where its route starts.
    FOR i IN 0..1 LOOP
        v_start := (((v_today + ((7 - extract(dow FROM v_today)::int) % 7 + 7 * i + CASE WHEN extract(dow FROM v_today) = 0 THEN 7 ELSE 0 END))::timestamp
                     + interval '9 hours') AT TIME ZONE 'Europe/Madrid');
        v_offset := round(extract(epoch FROM
            ((v_start AT TIME ZONE 'Europe/Madrid') - (v_start AT TIME ZONE 'UTC'))) / 60)::int;
        INSERT INTO calendar.planned_rides (
            id, club_id, created_by_user_id, title, starts_at, utc_offset_minutes, meeting_name,
            meeting_latitude, meeting_longitude, route_id, pace, no_drop, notes, max_riders, created_at, updated_at)
        SELECT gen_random_uuid(), v_club, v_coach,
               CASE i WHEN 0 THEN 'Sunday club ride' ELSE 'Gravel hills ride' END,
               v_start, v_offset, 'Club meeting point, Girona',
               l.latitude[1], l.longitude[1], r.id,
               CASE i WHEN 0 THEN 'steady' ELSE 'easy' END, true,
               CASE i WHEN 0 THEN 'Coffee afterwards.' ELSE 'Bring a spare tube.' END,
               NULL, v_now - interval '5 days', v_now - interval '5 days'
        FROM routes.routes r
        JOIN routes.route_lines l ON l.route_id = r.id
        WHERE r.club_id = v_club AND r.name = CASE i WHEN 0 THEN 'Sunday road loop' ELSE 'Gravel hills' END;
    END LOOP;

    INSERT INTO calendar.ride_sign_ups (planned_ride_id, user_id, created_at)
    SELECT p.id, dm.user_id, v_now - interval '2 days'
    FROM calendar.planned_rides p
    CROSS JOIN demo_members dm
    WHERE p.club_id = v_club AND p.title = 'Sunday club ride';

    RAISE NOTICE 'Demo data seeded for club "%": % members.',
        v_club_name,
        (SELECT count(*) FROM demo_members);
END
$seed$;
