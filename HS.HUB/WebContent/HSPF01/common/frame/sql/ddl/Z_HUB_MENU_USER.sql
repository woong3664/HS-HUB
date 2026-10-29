--------------------------------------------------------------------------------
-- 화승HUB 메뉴 추가 : 관리 > 사용자 관리 (Tibero)
--
--   선행 : Z_HUB_MENU_HSPF.sql / Z_HUB_MENU_TRIM.sql / Z_HUB_MENU_NEWPROD.sql
--   화면 : /HSPF01/HUB/admin/hub_user/HUB_USER.jsp
--
--   [이 스크립트가 하는 일]
--     1) '관리'(HUB_ADMIN) 섹션을 다시 켠다. (Z_HUB_MENU_TRIM.sql 에서 내렸던 섹션)
--        '권한 관리'(HUB_PERM) 는 화면이 없으므로 그대로 둔다.
--     2) 그 아래 '사용자 관리'(HUB_USER) 메뉴를 만든다.
--     3) 구매팀 전용 권한을 준다.
--
--   [구매팀 = 가상 롤 HUB_BUYER]
--     구매팀은 아래 두 조건 중 하나다.
--         ROLE_CD = 'AD'
--         BP_CD = '00000' AND DEPT_CD = '7101'
--     7101 부서원의 ROLE_CD 는 AD_HSPF_SWM / AD_D_S_T 인데, 이 두 롤은 3111 / 2411 등
--     다른 부서도 쓴다. 롤에 메뉴를 주면 구매팀이 아닌 사람에게도 보인다.
--     그래서 실제 롤이 아닌 가상 롤 HUB_BUYER 에 권한을 주고,
--     HubMenuList.jsp 가 위 조건에 맞는 사용자에게 HUB_BUYER 권한을 추가로 얹는다.
--     (Z_HUB_MENU_AUTH_HSPF.ROLE_CD 는 Z_ROLE_HSPF 와 FK 가 없어 등록 없이 쓸 수 있다)
--
--   [Z_HUB_MENU_AUTH_SEED.sql 과의 관계]
--     시드는 USE_YN='Y' 인 모든 PGM 메뉴를 AD / HUB_TECH / SU 에 준다.
--     HUB_USER 가 기술팀/공급사에 새지 않도록 시드의 DENY 목록에 3줄을 추가해 두었다.
--     Z_HUB_MENU_TRIM.sql 의 KEEP 목록에도 HUB_ADMIN / HUB_USER 를 추가했다.
--
--   [재실행 안전]
--     HUB_USER 의 메뉴/권한 행을 지우고 다시 넣는다.
--
--   [주의] Z_HUB_MENU_HSPF 는 HSPLATFORM(운영)에만 있다.
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- 1. 기존 행 정리 (재실행 대비)
--------------------------------------------------------------------------------
DELETE FROM Z_HUB_MENU_AUTH_HSPF
 WHERE COMP_ID = 'HSN'
   AND MENU_ID = 'HUB_USER';

DELETE FROM Z_HUB_MENU_HSPF
 WHERE COMP_ID = 'HSN'
   AND MENU_ID = 'HUB_USER';


--------------------------------------------------------------------------------
-- 2. 관리 섹션 켜기
--------------------------------------------------------------------------------
UPDATE Z_HUB_MENU_HSPF
   SET USE_YN      = 'Y',
       UPDT_USR_ID = 'SYSTEM',
       UPDT_DT     = SYSTIMESTAMP
 WHERE COMP_ID = 'HSN'
   AND MENU_ID = 'HUB_ADMIN';

-- 기대 결과 : 1행


--------------------------------------------------------------------------------
-- 3. 메뉴 마스터
--    SORT_SEQ 20 : 권한 관리(10) 다음
--------------------------------------------------------------------------------
INSERT INTO Z_HUB_MENU_HSPF
    (COMP_ID, MENU_ID, MENU_NM, UP_MENU_ID, MENU_LVL, SORT_SEQ, MENU_TYPE, MENU_URL,
     ICON_CLS, BADGE_KEY, READY_YN, USE_YN, DESCR,
     INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
VALUES
    ('HSN', 'HUB_USER', '사용자 관리', 'HUB_ADMIN', 2, 20, 'PGM',
     '/HSPF01/HUB/admin/hub_user/HUB_USER.jsp',
     'fa-users', NULL, 'Y', 'Y', '구매팀 전용. 구매/기술/공급사 계정 조회, 추가, 수정, 비밀번호 초기화',
     'SYSTEM', SYSTIMESTAMP, 'SYSTEM', SYSTIMESTAMP);


--------------------------------------------------------------------------------
-- 4. 메뉴 권한 : 구매팀(HUB_BUYER) 만
--------------------------------------------------------------------------------
INSERT INTO Z_HUB_MENU_AUTH_HSPF
    (COMP_ID, ROLE_CD, MENU_ID, READ_YN, WRITE_YN, APPR_YN, USE_YN,
     INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
VALUES
    ('HSN', 'HUB_BUYER', 'HUB_USER', 'Y', 'Y', 'N', 'Y',
     'SYSTEM', SYSTIMESTAMP, 'SYSTEM', SYSTIMESTAMP);


--------------------------------------------------------------------------------
-- 5. 커밋
--------------------------------------------------------------------------------
COMMIT;


--------------------------------------------------------------------------------
-- 6. 검증
--------------------------------------------------------------------------------
-- 6-1. 트리
-- SELECT LPAD(' ', (MENU_LVL - 1) * 4) || MENU_NM AS MENU_TREE, MENU_ID, MENU_URL, USE_YN
--   FROM Z_HUB_MENU_HSPF
--  WHERE COMP_ID = 'HSN' AND USE_YN = 'Y'
--  START WITH UP_MENU_ID IS NULL
--  CONNECT BY PRIOR MENU_ID = UP_MENU_ID
--  ORDER SIBLINGS BY SORT_SEQ;
--   -> ... 관리 / 사용자 관리

-- 6-2. 사용자 관리 메뉴가 보일 사람 (= 구매팀)
-- SELECT USR_ID, USR_NM, ROLE_CD, BP_CD, DEPT_CD
--   FROM Z_USR_INFO_HSPF
--  WHERE COMP_ID = 'HSN' AND USE_YN = 'Y'
--    AND (ROLE_CD = 'AD' OR (BP_CD = '00000' AND DEPT_CD = '7101'))
--  ORDER BY USR_ID;


--------------------------------------------------------------------------------
-- 7. 롤백
--------------------------------------------------------------------------------
-- DELETE FROM Z_HUB_MENU_AUTH_HSPF WHERE COMP_ID = 'HSN' AND MENU_ID = 'HUB_USER';
-- DELETE FROM Z_HUB_MENU_HSPF      WHERE COMP_ID = 'HSN' AND MENU_ID = 'HUB_USER';
-- UPDATE Z_HUB_MENU_HSPF SET USE_YN = 'N', UPDT_USR_ID = 'SYSTEM', UPDT_DT = SYSTIMESTAMP
--  WHERE COMP_ID = 'HSN' AND MENU_ID = 'HUB_ADMIN';
-- COMMIT;
