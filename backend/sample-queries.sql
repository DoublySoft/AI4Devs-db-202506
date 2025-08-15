-- AI4Devs Database - Sample Queries
-- Use these queries to test and verify your database setup

-- =====================================================
-- BASIC VERIFICATION QUERIES
-- =====================================================

-- 1. Check all tables exist
SELECT table_name, table_type 
FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;

-- 2. Check table row counts
SELECT 
    'companies' as table_name, COUNT(*) as row_count FROM companies
UNION ALL
SELECT 'employees', COUNT(*) FROM employees
UNION ALL
SELECT 'interview_types', COUNT(*) FROM interview_types
UNION ALL
SELECT 'interview_flows', COUNT(*) FROM interview_flows
UNION ALL
SELECT 'interview_steps', COUNT(*) FROM interview_steps
UNION ALL
SELECT 'positions', COUNT(*) FROM positions
UNION ALL
SELECT 'candidates', COUNT(*) FROM candidates
UNION ALL
SELECT 'applications', COUNT(*) FROM applications
UNION ALL
SELECT 'interviews', COUNT(*) FROM interviews
UNION ALL
SELECT 'educations', COUNT(*) FROM educations
UNION ALL
SELECT 'work_experiences', COUNT(*) FROM work_experiences
UNION ALL
SELECT 'resumes', COUNT(*) FROM resumes;

-- =====================================================
-- COMPANY AND EMPLOYEE QUERIES
-- =====================================================

-- 3. List all companies with employee count
SELECT 
    c.name as company_name,
    COUNT(e.id) as employee_count,
    c.created_at
FROM companies c
LEFT JOIN employees e ON c.id = e.company_id
GROUP BY c.id, c.name, c.created_at
ORDER BY c.name;

-- 4. Find employees by company and role
SELECT 
    c.name as company,
    e.name as employee_name,
    e.email,
    e.role,
    e.is_active
FROM employees e
JOIN companies c ON e.company_id = c.id
WHERE e.is_active = true
ORDER BY c.name, e.role, e.name;

-- =====================================================
-- POSITION QUERIES
-- =====================================================

-- 5. List all published positions with company info
SELECT 
    p.title,
    c.name as company,
    p.location,
    p.employment_type,
    p.salary_min,
    p.salary_max,
    p.status,
    p.application_deadline
FROM positions p
JOIN companies c ON p.company_id = c.id
WHERE p.is_visible = true AND p.status = 'PUBLISHED'
ORDER BY c.name, p.title;

-- 6. Find positions by salary range
SELECT 
    p.title,
    c.name as company,
    p.location,
    p.salary_min,
    p.salary_max,
    ROUND((p.salary_min + p.salary_max) / 2, 2) as avg_salary
FROM positions p
JOIN companies c ON p.company_id = c.id
WHERE p.salary_min IS NOT NULL 
    AND p.salary_max IS NOT NULL
    AND p.status = 'PUBLISHED'
ORDER BY avg_salary DESC;

-- 7. Count positions by status and company
SELECT 
    c.name as company,
    p.status,
    COUNT(*) as position_count
FROM positions p
JOIN companies c ON p.company_id = c.id
GROUP BY c.name, p.status
ORDER BY c.name, p.status;

-- =====================================================
-- INTERVIEW FLOW QUERIES
-- =====================================================

-- 8. View complete interview flows with steps
SELECT 
    if.description as flow_description,
    ist.name as step_name,
    ist.order_index,
    it.name as interview_type,
    it.description as type_description
FROM interview_flows if
JOIN interview_steps ist ON if.id = ist.interview_flow_id
JOIN interview_types it ON ist.interview_type_id = it.id
ORDER BY if.id, ist.order_index;

-- 9. Count interview steps per flow
SELECT 
    if.description as flow,
    COUNT(ist.id) as step_count
FROM interview_flows if
LEFT JOIN interview_steps ist ON if.id = ist.interview_flow_id
GROUP BY if.id, if.description
ORDER BY step_count DESC;

-- =====================================================
-- CANDIDATE AND APPLICATION QUERIES
-- =====================================================

-- 10. List all candidates with application count
SELECT 
    c.first_name,
    c.last_name,
    c.email,
    c.phone,
    COUNT(a.id) as application_count,
    c.created_at
FROM candidates c
LEFT JOIN applications a ON c.id = a.candidate_id
GROUP BY c.id, c.first_name, c.last_name, c.email, c.phone, c.created_at
ORDER BY application_count DESC, c.last_name;

-- 11. Find applications by status
SELECT 
    a.status,
    p.title as position,
    c.name as company,
    CONCAT(can.first_name, ' ', can.last_name) as candidate_name,
    a.application_date,
    a.notes
FROM applications a
JOIN positions p ON a.position_id = p.id
JOIN companies c ON p.company_id = c.id
JOIN candidates can ON a.candidate_id = can.id
ORDER BY a.status, a.application_date DESC;

-- 12. Get candidate's complete application history
SELECT 
    CONCAT(c.first_name, ' ', c.last_name) as candidate_name,
    p.title as position,
    c.name as company,
    a.status,
    a.application_date,
    a.notes
FROM applications a
JOIN candidates c ON a.candidate_id = c.id
JOIN positions p ON a.position_id = p.id
JOIN companies c ON p.company_id = c.id
WHERE c.email = 'alice.brown@email.com'  -- Replace with actual email
ORDER BY a.application_date DESC;

-- =====================================================
-- INTERVIEW QUERIES
-- =====================================================

-- 13. View upcoming interviews
SELECT 
    i.interview_date,
    CONCAT(c.first_name, ' ', c.last_name) as candidate_name,
    p.title as position,
    c.name as company,
    ist.name as interview_step,
    it.name as interview_type,
    CONCAT(e.first_name, ' ', e.last_name) as interviewer,
    i.result
FROM interviews i
JOIN applications a ON i.application_id = a.id
JOIN candidates c ON a.candidate_id = c.id
JOIN positions p ON a.position_id = p.id
JOIN companies c ON p.company_id = c.id
JOIN interview_steps ist ON i.interview_step_id = ist.id
JOIN interview_types it ON ist.interview_type_id = it.id
JOIN employees e ON i.employee_id = e.id
WHERE i.interview_date >= NOW()
ORDER BY i.interview_date;

-- 14. Interview results summary by step
SELECT 
    ist.name as interview_step,
    it.name as interview_type,
    COUNT(*) as total_interviews,
    COUNT(CASE WHEN i.result = 'PASSED' THEN 1 END) as passed,
    COUNT(CASE WHEN i.result = 'FAILED' THEN 1 END) as failed,
    COUNT(CASE WHEN i.result = 'PENDING' THEN 1 END) as pending,
    ROUND(AVG(i.score), 1) as avg_score
FROM interviews i
JOIN interview_steps ist ON i.interview_step_id = ist.id
JOIN interview_types it ON ist.interview_type_id = it.id
GROUP BY ist.id, ist.name, it.name
ORDER BY ist.order_index;

-- 15. Employee interview workload
SELECT 
    CONCAT(e.first_name, ' ', e.last_name) as interviewer,
    c.name as company,
    e.role,
    COUNT(i.id) as interviews_conducted,
    COUNT(CASE WHEN i.result = 'PASSED' THEN 1 END) as candidates_passed,
    COUNT(CASE WHEN i.result = 'FAILED' THEN 1 END) as candidates_failed
FROM employees e
JOIN companies c ON e.company_id = c.id
LEFT JOIN interviews i ON e.id = i.employee_id
GROUP BY e.id, e.first_name, e.last_name, c.name, e.role
ORDER BY interviews_conducted DESC;

-- =====================================================
-- ANALYTICS QUERIES
-- =====================================================

-- 16. Application success rate by position
SELECT 
    p.title as position,
    c.name as company,
    COUNT(a.id) as total_applications,
    COUNT(CASE WHEN a.status = 'ACCEPTED' THEN 1 END) as accepted,
    COUNT(CASE WHEN a.status = 'REJECTED' THEN 1 END) as rejected,
    ROUND(
        COUNT(CASE WHEN a.status = 'ACCEPTED' THEN 1 END) * 100.0 / COUNT(a.id), 
        1
    ) as success_rate_percent
FROM applications a
JOIN positions p ON a.position_id = p.id
JOIN companies c ON p.company_id = c.id
GROUP BY p.id, p.title, c.name
HAVING COUNT(a.id) > 0
ORDER BY success_rate_percent DESC;

-- 17. Time to hire analysis
SELECT 
    p.title as position,
    c.name as company,
    MIN(a.application_date) as first_application,
    MAX(a.application_date) as last_application,
    COUNT(a.id) as total_applications,
    ROUND(
        EXTRACT(EPOCH FROM (MAX(a.application_date) - MIN(a.application_date))) / 86400, 
        1
    ) as days_between_applications
FROM applications a
JOIN positions p ON a.position_id = p.id
JOIN companies c ON p.company_id = c.id
GROUP BY p.id, p.title, c.name
HAVING COUNT(a.id) > 1
ORDER BY days_between_applications DESC;

-- 18. Candidate pipeline status
SELECT 
    a.status,
    COUNT(*) as count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) as percentage
FROM applications a
GROUP BY a.status
ORDER BY count DESC;

-- =====================================================
-- COMPLEX BUSINESS QUERIES
-- =====================================================

-- 19. Find candidates ready for next interview step
SELECT 
    CONCAT(c.first_name, ' ', c.last_name) as candidate_name,
    p.title as position,
    c.name as company,
    a.status as application_status,
    ist.name as current_step,
    ist.order_index as step_number,
    it.name as interview_type,
    CASE 
        WHEN i.result = 'PASSED' THEN 'Ready for next step'
        WHEN i.result = 'FAILED' THEN 'Failed - needs review'
        WHEN i.result = 'PENDING' THEN 'Interview scheduled'
        ELSE 'No interview yet'
    END as status_summary
FROM applications a
JOIN candidates c ON a.candidate_id = c.id
JOIN positions p ON a.position_id = p.id
JOIN companies c ON p.company_id = c.id
JOIN interview_flows if ON p.interview_flow_id = if.id
JOIN interview_steps ist ON if.id = ist.interview_flow_id
LEFT JOIN interviews i ON a.id = i.application_id AND ist.id = i.interview_step_id
JOIN interview_types it ON ist.interview_type_id = it.id
WHERE a.status IN ('UNDER_REVIEW', 'INTERVIEW_SCHEDULED')
ORDER BY c.name, p.title, ist.order_index;

-- 20. Company hiring performance dashboard
SELECT 
    c.name as company,
    COUNT(DISTINCT p.id) as total_positions,
    COUNT(DISTINCT CASE WHEN p.status = 'PUBLISHED' THEN p.id END) as active_positions,
    COUNT(DISTINCT CASE WHEN p.status = 'FILLED' THEN p.id END) as filled_positions,
    COUNT(DISTINCT a.id) as total_applications,
    COUNT(DISTINCT a.candidate_id) as unique_candidates,
    ROUND(
        COUNT(DISTINCT CASE WHEN p.status = 'FILLED' THEN p.id END) * 100.0 / 
        COUNT(DISTINCT p.id), 
        1
    ) as fill_rate_percent
FROM companies c
LEFT JOIN positions p ON c.id = p.company_id
LEFT JOIN applications a ON p.id = a.position_id
GROUP BY c.id, c.name
ORDER BY fill_rate_percent DESC;

-- =====================================================
-- DATA INTEGRITY CHECKS
-- =====================================================

-- 21. Check for orphaned records
SELECT 'applications without positions' as issue, COUNT(*) as count
FROM applications a
LEFT JOIN positions p ON a.position_id = p.id
WHERE p.id IS NULL
UNION ALL
SELECT 'interviews without applications', COUNT(*)
FROM interviews i
LEFT JOIN applications a ON i.application_id = a.id
WHERE a.id IS NULL
UNION ALL
SELECT 'interview steps without flows', COUNT(*)
FROM interview_steps ist
LEFT JOIN interview_flows if ON ist.interview_flow_id = if.id
WHERE if.id IS NULL;

-- 22. Validate interview step ordering
SELECT 
    if.description as flow,
    ist.order_index,
    ist.name as step_name,
    CASE 
        WHEN ist.order_index = LAG(ist.order_index) OVER (PARTITION BY if.id ORDER BY ist.order_index) 
        THEN 'DUPLICATE ORDER'
        WHEN ist.order_index != ROW_NUMBER() OVER (PARTITION BY if.id ORDER BY ist.order_index)
        THEN 'GAP IN ORDERING'
        ELSE 'OK'
    END as validation_status
FROM interview_steps ist
JOIN interview_flows if ON ist.interview_flow_id = if.id
ORDER BY if.id, ist.order_index;

-- =====================================================
-- PERFORMANCE MONITORING
-- =====================================================

-- 23. Check table sizes and row counts
SELECT 
    schemaname,
    tablename,
    attname,
    n_distinct,
    correlation
FROM pg_stats 
WHERE schemaname = 'public'
ORDER BY tablename, attname;

-- 24. Check index usage
SELECT 
    schemaname,
    tablename,
    indexname,
    idx_scan,
    idx_tup_read,
    idx_tup_fetch
FROM pg_stat_user_indexes
WHERE schemaname = 'public'
ORDER BY idx_scan DESC;
