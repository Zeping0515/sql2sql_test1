-- Medical Research Topic: Type 2 Diabetes with Cardiovascular Outcomes
-- Research Question: What are the characteristics of clinical trials studying cardiovascular outcomes in Type 2 Diabetes patients?
-- Medical Rationale: Cardiovascular disease is the leading cause of mortality in Type 2 Diabetes patients. Understanding the landscape of clinical trials targeting cardiovascular outcomes in this population is crucial for identifying evidence gaps and guiding future research directions.
-- All Queries Valid: True

-- Identify INTERVENTIONAL trials for Type 2 Diabetes with cardiovascular outcome measures
SELECT s.nct_id, s.brief_title, s.phase, s.enrollment, o.outcome_type, o.title AS outcome_measure FROM ctgov.studies s JOIN ctgov.outcomes o ON s.nct_id = o.nct_id WHERE EXISTS (SELECT 1 FROM ctgov.conditions c WHERE c.nct_id = s.nct_id AND (c.downcase_name LIKE '%type 2 diabetes%' OR c.downcase_name LIKE '%t2dm%')) AND o.outcome_type IN ('PRIMARY', 'SECONDARY') AND (o.title LIKE '%Major Adverse Cardiovascular Event%' OR o.title LIKE '%MACE%' OR o.title LIKE '%mortality%' OR o.title LIKE '%cardiovascular death%') AND s.study_type = 'INTERVENTIONAL' ORDER BY s.enrollment DESC;

-- Count trials by phase studying cardiovascular outcomes in Type 2 Diabetes
SELECT s.phase, COUNT(DISTINCT s.nct_id) AS trial_count FROM ctgov.studies s WHERE EXISTS (SELECT 1 FROM ctgov.conditions c WHERE c.nct_id = s.nct_id AND (c.downcase_name LIKE '%type 2 diabetes%' OR c.downcase_name LIKE '%t2dm%')) AND EXISTS (SELECT 1 FROM ctgov.outcomes o WHERE o.nct_id = s.nct_id AND (o.title LIKE '%Major Adverse Cardiovascular Event%' OR o.title LIKE '%MACE%' OR o.title LIKE '%mortality%' OR o.title LIKE '%cardiovascular death%')) AND s.study_type = 'INTERVENTIONAL' GROUP BY s.phase ORDER BY trial_count DESC;

-- Analyze intervention types in Type 2 Diabetes cardiovascular outcome trials
SELECT i.intervention_type, COUNT(DISTINCT s.nct_id) AS trial_count FROM ctgov.studies s JOIN ctgov.interventions i ON s.nct_id = i.nct_id WHERE EXISTS (SELECT 1 FROM ctgov.conditions c WHERE c.nct_id = s.nct_id AND (c.downcase_name LIKE '%type 2 diabetes%' OR c.downcase_name LIKE '%t2dm%')) AND EXISTS (SELECT 1 FROM ctgov.outcomes o WHERE o.nct_id = s.nct_id AND (o.title LIKE '%Major Adverse Cardiovascular Event%' OR o.title LIKE '%MACE%' OR o.title LIKE '%mortality%' OR o.title LIKE '%cardiovascular death%')) AND s.study_type = 'INTERVENTIONAL' GROUP BY i.intervention_type ORDER BY trial_count DESC;

-- Identify most common cardiovascular outcome measures in Type 2 Diabetes trials
SELECT o.title AS outcome_measure, COUNT(DISTINCT s.nct_id) AS trial_count FROM ctgov.studies s JOIN ctgov.outcomes o ON s.nct_id = o.nct_id WHERE EXISTS (SELECT 1 FROM ctgov.conditions c WHERE c.nct_id = s.nct_id AND (c.downcase_name LIKE '%type 2 diabetes%' OR c.downcase_name LIKE '%t2dm%')) AND o.outcome_type IN ('PRIMARY', 'SECONDARY') AND (o.title LIKE '%cardiovascular%' OR o.title LIKE '%heart%' OR o.title LIKE '%stroke%') AND s.study_type = 'INTERVENTIONAL' GROUP BY o.title ORDER BY trial_count DESC LIMIT 10;

