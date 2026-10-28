--------------------------------------------------------------------------------
-- 화승HUB 메뉴 추가 : 신규제품 (Tibero)
--
--   선행 : Z_HUB_MENU_SOURCING.sql
--          /HSPF01/HUB/common/sql/ddl/04_HUB_NEWPROD_DDL.sql
--          /HSPF01/HUB/common/sql/ddl/05_HUB_NEWPROD_PROC.sql
--
--   [이 스크립트가 하는 일]
--     1) '소싱' 섹션 아래에 '신규제품' 섹션과 메뉴 3개를 만든다.
--          소싱 (HUB_WORK)                    신규제품 (HUB_NEWPROD)
--            소싱 현황   HUB_PRODUCT            신규 제품 제안        HUB_NP_PROP
--            소싱 요청   HUB_SOURCING           신규 제품 제안 현황   HUB_NP_STATUS
--            승인 관리   HUB_APPROVAL           승인 관리             HUB_NP_APPROVAL
--
--     2) 메뉴 권한 : 소싱과 같은 규칙으로 준다.
--          기안 메뉴는 기안자만, 현황은 전원, 승인 관리는 판단하는 쪽만.
--          소싱은 기술팀이 기안하고 구매팀이 승인하지만,
--          신규제품은 공급사가 기안하고 구매팀(접수) -> 기술팀(승인) 2단계로 판단한다.
--
--                         신규 제품 제안   제안 현황   승인 관리
--          SU       공급처      O              O           -
--          AD       구매팀      -              O           O   (접수 / 미접수)
--          HUB_TECH 기술팀      -              O           O   (승인 / 미승인)
--
--          READ/WRITE/APPR_YN 값도 소싱 메뉴의 같은 자리 값과 맞췄다.
--
--   [재실행 안전]
--     대상 MENU_ID 4개의 메뉴/권한 행을 지우고 다시 넣는다.
--
--   [주의] Z_HUB_MENU_HSPF 는 HSPLATFORM(운영)에만 있다.
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- 1. 기존 행 정리 (재실행 대비)
--------------------------------------------------------------------------------
DELETE FROM Z_HUB_MENU_AUTH_HSPF
 WHERE COMP_ID = 'HSN'
   AND MENU_ID IN ('HUB_NEWPROD', 'HUB_NP_PROP', 'HUB_NP_STATUS', 'HUB_NP_APPROVAL');

DELETE FROM Z_HUB_MENU_HSPF
 WHERE COMP_ID = 'HSN'
   AND MENU_ID IN ('HUB_NEWPROD', 'HUB_NP_PROP', 'HUB_NP_STATUS', 'HUB_NP_APPROVAL');


--------------------------------------------------------------------------------
-- 2. 메뉴 마스터
--    섹션 SORT_SEQ 25 : 소싱(20) 바로 아래, 협업(30) 위.
--------------------------------------------------------------------------------
INSERT INTO Z_HUB_MENU_HSPF
    (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL,
     ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR,
     INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
VALUES
    ('HSN', 'HUB_NEWPROD', '신규제품', NULL, 1, 25, 'SECTION', NULL,
     NULL, NULL, 'Y', 'Y', '공급사 발의 신규제품 프로세스',
     'SYSTEM', SYSTIMESTAMP, 'SYSTEM', SYSTIMESTAMP);

INSERT INTO Z_HUB_MENU_HSPF
    (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL,
     ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR,
     INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
VALUES
    ('HSN', 'HUB_NP_PROP', '신규 제품 제안', 'HUB_NEWPROD', 2, 10, 'PGM',
     '/HSPF01/HUB/work/hub_np_prop/HUB_NP_PROP.jsp',
     'fa-lightbulb-o', NULL, 'Y', 'Y', '공급사 신규품목 작성/제출',
     'SYSTEM', SYSTIMESTAMP, 'SYSTEM', SYSTIMESTAMP);

INSERT INTO Z_HUB_MENU_HSPF
    (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL,
     ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR,
     INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
VALUES
    ('HSN', 'HUB_NP_STATUS', '신규 제품 제안 현황', 'HUB_NEWPROD', 2, 20, 'PGM',
     '/HSPF01/HUB/work/hub_np_status/HUB_NP_STATUS.jsp',
     'fa-tasks', NULL, 'Y', 'Y', '구매팀 접수 / 기술팀 승인 진행 현황',
     'SYSTEM', SYSTIMESTAMP, 'SYSTEM', SYSTIMESTAMP);

INSERT INTO Z_HUB_MENU_HSPF
    (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL,
     ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR,
     INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
VALUES
    ('HSN', 'HUB_NP_APPROVAL', '승인 관리', 'HUB_NEWPROD', 2, 30, 'PGM',
     '/HSPF01/HUB/work/hub_np_approval/HUB_NP_APPROVAL.jsp',
     'fa-inbox', NULL, 'Y', 'Y', '구매팀 접수 판단 / 기술팀 승인 판단',
     'SYSTEM', SYSTIMESTAMP, 'SYSTEM', SYSTIMESTAMP);


--------------------------------------------------------------------------------
-- 3. 메뉴 권한
--    섹션(HUB_NEWPROD)에는 권한행을 넣지 않는다. 사유는 Z_HUB_MENU_AUTH_SEED.sql 참고.
--------------------------------------------------------------------------------
INSERT INTO Z_HUB_MENU_AUTH_HSPF
    (COMP_ID, ROLE_CD, MENU_ID, READ_YN, WRITE_YN, APPR_YN, USE_YN,
     INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
SELECT 'HSN', R.ROLE_CD, R.MENU_ID, 'Y', R.WRITE_YN, R.APPR_YN, 'Y',
       'SYSTEM', SYSTIMESTAMP, 'SYSTEM', SYSTIMESTAMP
  FROM (           SELECT 'SU'       AS ROLE_CD, 'HUB_NP_PROP'     AS MENU_ID, 'Y' AS WRITE_YN, 'N' AS APPR_YN FROM DUAL
         UNION ALL SELECT 'AD',       'HUB_NP_STATUS',   'Y', 'Y' FROM DUAL
         UNION ALL SELECT 'HUB_TECH', 'HUB_NP_STATUS',   'Y', 'N' FROM DUAL
         UNION ALL SELECT 'SU',       'HUB_NP_STATUS',   'Y', 'N' FROM DUAL
         UNION ALL SELECT 'AD',       'HUB_NP_APPROVAL', 'Y', 'Y' FROM DUAL
         UNION ALL SELECT 'HUB_TECH', 'HUB_NP_APPROVAL', 'Y', 'Y' FROM DUAL ) R;

-- 기대 결과 : 6행


--------------------------------------------------------------------------------
-- 4. 커밋
--------------------------------------------------------------------------------
COMMIT;


--------------------------------------------------------------------------------
-- 5. 검증
--------------------------------------------------------------------------------
-- 5-1. 트리
-- SELECT LPAD(' ', (MENU_LVL - 1) * 4) || MENU_NM AS MENU_TREE, MENU_ID, MENU_URL
--   FROM Z_HUB_MENU_HSPF
--  WHERE COMP_ID = 'HSN' AND USE_YN = 'Y'
--  START WITH UP_MENU_ID IS NULL
--  CONNECT BY PRIOR MENU_ID = UP_MENU_ID
--  ORDER SIBLINGS BY SORT_SEQ;
--   -> 소싱
--        소싱 현황 / 소싱 요청 / 승인 관리
--      신규제품
--        신규 제품 제안 / 신규 제품 제안 현황 / 승인 관리

-- 5-2. 롤별로 보이는 메뉴 (HubMenuList.jsp 와 같은 조건)
-- SELECT A.ROLE_CD, S.MENU_NM AS SECTION_NM, M.MENU_NM, A.WRITE_YN, A.APPR_YN
--   FROM Z_HUB_MENU_AUTH_HSPF A
--        INNER JOIN Z_HUB_MENU_HSPF M
--          ON M.COMP_ID = A.COMP_ID AND M.MENU_ID = A.MENU_ID
--        LEFT OUTER JOIN Z_HUB_MENU_HSPF S
--          ON S.COMP_ID = M.COMP_ID AND S.MENU_ID = M.UP_MENU_ID
--  WHERE A.COMP_ID = 'HSN'
--    AND A.USE_YN  = 'Y' AND A.READ_YN = 'Y'
--    AND M.USE_YN  = 'Y'
--  ORDER BY A.ROLE_CD, S.SORT_SEQ, M.SORT_SEQ;
--   -> AD        소싱 현황 / 승인 관리             | 신규 제품 제안 현황 / 승인 관리
--      HUB_TECH  소싱 현황 / 소싱 요청             | 신규 제품 제안 현황 / 승인 관리
--      SU        소싱 현황                         | 신규 제품 제안 / 신규 제품 제안 현황


--------------------------------------------------------------------------------
-- 6. 롤백
--------------------------------------------------------------------------------
-- DELETE FROM Z_HUB_MENU_AUTH_HSPF
--  WHERE COMP_ID = 'HSN'
--    AND MENU_ID IN ('HUB_NEWPROD', 'HUB_NP_PROP', 'HUB_NP_STATUS', 'HUB_NP_APPROVAL');
-- DELETE FROM Z_HUB_MENU_HSPF
--  WHERE COMP_ID = 'HSN'
--    AND MENU_ID IN ('HUB_NEWPROD', 'HUB_NP_PROP', 'HUB_NP_STATUS', 'HUB_NP_APPROVAL');
-- COMMIT;
