--------------------------------------------------------------------------------
-- 화승HUB 메뉴 노출 범위 축소 (Tibero)
--
--   선행 : Z_HUB_MENU_HSPF.sql       (메뉴 마스터 + 권한 테이블 생성/시드)
--          Z_HUB_MENU_AUTH_SEED.sql  (AD / HUB_TECH / SU 권한 부여)
--
--   [이 스크립트가 하는 일]
--     지금 당장 필요한 3개 화면만 남기고 나머지 메뉴를 USE_YN = 'N' 으로 내린다.
--
--       남기는 메뉴            업무(HUB_WORK) 섹션
--                                제품 소개 및 제안   HUB_PRODUCT
--                                소싱 센터           HUB_SOURCING
--                                승인 관리           HUB_APPROVAL
--
--       내리는 메뉴            마이워크플레이스    HUB_WORKPLACE
--                              통합 대시보드       HUB_DASHBOARD
--                              HUB 워크플로우      HUB_WORKFLOW
--                              공급망 인벤토리     HUB_SUPPLIER
--                              실시간 채팅         HUB_CHAT
--                              일정 관리           HUB_CALENDAR
--                              서베이              HUB_SURVEY
--                              권한 관리           HUB_PERM
--
--       내리는 섹션            홈   HUB_HOME     (하위 메뉴가 전부 내려가 빈 섹션)
--                              협업 HUB_COLLAB
--                              관리 HUB_ADMIN
--
--   [왜 USE_YN 인가]
--     HubMenuList.jsp 가 모든 레벨에서 M.USE_YN = 'Y' 로 거른다.
--     READY_YN = 'N' 은 트리에 보이되 클릭 시 "준비중" 토스트만 띄우는 값이라
--     메뉴 자체를 감추지 못한다. 안 보이게 하려면 USE_YN 이어야 한다.
--
--   [권한행(Z_HUB_MENU_AUTH_HSPF)은 건드리지 않는다]
--     위 JSP 가 메뉴 마스터의 USE_YN 을 먼저 보므로, 내린 메뉴의 권한행이 남아
--     있어도 노출되지 않는다. 권한행을 지우지 않고 두면 나중에 메뉴를 다시 열 때
--     USE_YN 한 개만 'Y' 로 되돌리면 된다. 되돌릴 레버를 하나로 유지하는 것이 목적이다.
--
--   [재실행 안전]
--     아래 KEEP 목록 기준으로 전체를 다시 맞추므로 몇 번 실행해도 결과가 같다.
--     메뉴를 열거나 막고 싶으면 3-1 / 3-2 의 MENU_ID 목록만 같이 고치면 된다.
--     (두 목록은 항상 동일해야 한다)
--
--   [주의] Z_HUB_MENU_AUTH_SEED.sql 을 이 스크립트 이후에 다시 돌리면
--          그 스크립트 3번 INSERT 가 M.USE_YN = 'Y' 인 메뉴만 대상으로 하므로
--          권한이 27행이 아니라 7행(AD 3 / HUB_TECH 3 / SU 1)만 들어간다.
--          메뉴를 다시 전부 열고 싶으면 아래 7-1 을 먼저 실행한 뒤 시드를 돌린다.
--
--   [주의] Z_HUB_MENU_HSPF 는 HSPLATFORM(운영)에만 있고 HSPLATFORM_TEST 에는 없다.
--          테스트 선반영이 필요하면 선행 2개 스크립트부터 TEST 에 올려야 한다.
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- 1. 현재 상태 확인 (실행 전)
--------------------------------------------------------------------------------
-- SELECT LPAD(' ', (MENU_LVL - 1) * 4) || MENU_NM AS MENU_TREE,
--        MENU_ID, MENU_TYPE, READY_YN, USE_YN
--   FROM Z_HUB_MENU_HSPF
--  WHERE COMP_ID = 'HSN'
--  START WITH UP_MENU_ID IS NULL
--  CONNECT BY PRIOR MENU_ID = UP_MENU_ID
--  ORDER SIBLINGS BY SORT_SEQ;
--   -> 적용 전 : 15행 전부 USE_YN = 'Y'


--------------------------------------------------------------------------------
-- 2. 백업 (선택)
--    되돌릴 때 7-2 로 이 스냅샷을 그대로 복원할 수 있다.
--------------------------------------------------------------------------------
-- CREATE TABLE Z_HUB_MENU_HSPF_BAK20261001 AS
-- SELECT COMP_ID, MENU_ID, USE_YN FROM Z_HUB_MENU_HSPF WHERE COMP_ID = 'HSN';


--------------------------------------------------------------------------------
-- 3. 노출 범위 적용
--------------------------------------------------------------------------------

-- 3-1. KEEP 목록 외 전부 사용안함
UPDATE Z_HUB_MENU_HSPF
   SET USE_YN      = 'N',
       UPDT_USR_ID = 'SYSTEM',
       UPDT_DT     = SYSTIMESTAMP
 WHERE COMP_ID  = 'HSN'
   AND MENU_ID NOT IN ('HUB_WORK', 'HUB_PRODUCT', 'HUB_SOURCING', 'HUB_APPROVAL',
                       'HUB_NEWPROD', 'HUB_NP_PROP', 'HUB_NP_STATUS', 'HUB_NP_APPROVAL',
                       'HUB_ADMIN', 'HUB_USER')
   AND USE_YN  <> 'N';

-- 기대 결과 : 11행 (PGM 8 + 빈 섹션 3)

-- 3-2. KEEP 목록은 켜 둔다 (재실행 시 복구용. 3-1 과 목록이 같아야 한다)
UPDATE Z_HUB_MENU_HSPF
   SET USE_YN      = 'Y',
       UPDT_USR_ID = 'SYSTEM',
       UPDT_DT     = SYSTIMESTAMP
 WHERE COMP_ID  = 'HSN'
   AND MENU_ID IN ('HUB_WORK', 'HUB_PRODUCT', 'HUB_SOURCING', 'HUB_APPROVAL',
                       'HUB_NEWPROD', 'HUB_NP_PROP', 'HUB_NP_STATUS', 'HUB_NP_APPROVAL',
                       'HUB_ADMIN', 'HUB_USER')
   AND USE_YN  <> 'Y';

-- 기대 결과 : 0행 (최초 적용 시. 이미 전부 'Y' 이므로)


--------------------------------------------------------------------------------
-- 4. 커밋
--------------------------------------------------------------------------------
COMMIT;


--------------------------------------------------------------------------------
-- 5. 검증
--------------------------------------------------------------------------------
-- 5-1. 적용 후 트리 (USE_YN = 'Y' 만)
-- SELECT LPAD(' ', (MENU_LVL - 1) * 4) || MENU_NM AS MENU_TREE,
--        MENU_ID, MENU_TYPE, MENU_URL, READY_YN
--   FROM Z_HUB_MENU_HSPF
--  WHERE COMP_ID = 'HSN' AND USE_YN = 'Y'
--  START WITH UP_MENU_ID IS NULL
--  CONNECT BY PRIOR MENU_ID = UP_MENU_ID
--  ORDER SIBLINGS BY SORT_SEQ;
--   -> 업무
--        제품 소개 및 제안
--        소싱 센터
--        승인 관리

-- 5-2. 롤별로 실제 보이는 메뉴 (HubMenuList.jsp 와 같은 조건)
-- SELECT A.ROLE_CD, M.MENU_NM, M.READY_YN
--   FROM Z_HUB_MENU_AUTH_HSPF A
--        INNER JOIN Z_HUB_MENU_HSPF M
--          ON M.COMP_ID = A.COMP_ID AND M.MENU_ID = A.MENU_ID
--  WHERE A.COMP_ID = 'HSN'
--    AND A.USE_YN  = 'Y'
--    AND A.READ_YN = 'Y'
--    AND M.USE_YN  = 'Y'
--  ORDER BY A.ROLE_CD, M.SORT_SEQ;
--   -> AD        소싱 현황 / 승인 관리
--      HUB_TECH  소싱 현황 / 소싱 요청
--      SU        소싱 현황
--      (Z_HUB_MENU_SOURCING.sql 적용 후 기준. 메뉴명도 그 스크립트에서 바뀐다)
--
--      SU 가 1개인 것은 의도된 결과다. Z_HUB_MENU_AUTH_SEED.sql 의 DENY 목록이
--      공급사에게 소싱 센터/승인 관리를 막고 있다(사내 요청·판단 과정 노출 방지).
--      공급사에게도 열어야 하면 그 스크립트의 DENY 목록에서 두 줄을 빼고 다시 돌린다.

-- 5-3. 남은 메뉴가 전부 화면 구축완료 상태인지
-- SELECT MENU_ID, MENU_NM, READY_YN, MENU_URL
--   FROM Z_HUB_MENU_HSPF
--  WHERE COMP_ID = 'HSN' AND USE_YN = 'Y' AND MENU_TYPE = 'PGM';
--   -> 3행 모두 READY_YN = 'Y' 여야 한다. 'N' 이면 클릭 시 "준비중" 토스트만 뜬다.


--------------------------------------------------------------------------------
-- 6. 메뉴를 하나씩 다시 열 때
--    섹션도 같이 열어야 한다. 섹션이 USE_YN = 'N' 이면 하위를 켜도 트리에 안 뜬다.
--------------------------------------------------------------------------------
-- 예) 통합 대시보드(업무 섹션 소속)만 다시 여는 경우 - 섹션이 이미 'Y' 라 메뉴만 켜면 된다
-- UPDATE Z_HUB_MENU_HSPF
--    SET USE_YN = 'Y', UPDT_USR_ID = 'SYSTEM', UPDT_DT = SYSTIMESTAMP
--  WHERE COMP_ID = 'HSN' AND MENU_ID = 'HUB_DASHBOARD';
-- COMMIT;

-- 예) 실시간 채팅(협업 섹션 소속)을 다시 여는 경우 - 섹션까지 같이 켜야 한다
-- UPDATE Z_HUB_MENU_HSPF
--    SET USE_YN = 'Y', UPDT_USR_ID = 'SYSTEM', UPDT_DT = SYSTIMESTAMP
--  WHERE COMP_ID = 'HSN' AND MENU_ID IN ('HUB_COLLAB', 'HUB_CHAT');
-- COMMIT;
--
-- 다시 연 메뉴는 3-1 / 3-2 의 KEEP 목록에도 추가해 둔다.
-- 그러지 않으면 이 스크립트를 다시 돌릴 때 또 내려간다.


--------------------------------------------------------------------------------
-- 7. 롤백
--------------------------------------------------------------------------------
-- 7-1. 전부 다시 열기 (적용 전 상태 = 15행 모두 USE_YN = 'Y')
-- UPDATE Z_HUB_MENU_HSPF
--    SET USE_YN = 'Y', UPDT_USR_ID = 'SYSTEM', UPDT_DT = SYSTIMESTAMP
--  WHERE COMP_ID = 'HSN' AND USE_YN <> 'Y';
-- COMMIT;

-- 7-2. 2번 백업 스냅샷으로 복원
-- UPDATE Z_HUB_MENU_HSPF M
--    SET M.USE_YN = (SELECT B.USE_YN FROM Z_HUB_MENU_HSPF_BAK20261001 B
--                     WHERE B.COMP_ID = M.COMP_ID AND B.MENU_ID = M.MENU_ID),
--        M.UPDT_USR_ID = 'SYSTEM',
--        M.UPDT_DT     = SYSTIMESTAMP
--  WHERE M.COMP_ID = 'HSN'
--    AND EXISTS (SELECT 1 FROM Z_HUB_MENU_HSPF_BAK20261001 B
--                 WHERE B.COMP_ID = M.COMP_ID AND B.MENU_ID = M.MENU_ID);
-- COMMIT;
