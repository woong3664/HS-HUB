--------------------------------------------------------------------------------
-- 화승HUB 메뉴 재구성 : 업무 -> 소싱 (Tibero)
--
--   선행 : Z_HUB_MENU_HSPF.sql / Z_HUB_MENU_AUTH_SEED.sql / Z_HUB_MENU_TRIM.sql
--
--   [이 스크립트가 하는 일]
--     1) 메뉴명 변경
--          HUB_WORK      업무               -> 소싱
--          HUB_PRODUCT   제품 소개 및 제안  -> 소싱 현황
--          HUB_SOURCING  소싱 센터          -> 소싱 요청
--          HUB_APPROVAL  승인 관리          (현행 유지)
--
--     2) 메뉴 권한 조정
--                         소싱 현황   소싱 요청   승인 관리
--          HUB_TECH 기술팀    O           O           -      <- 승인 관리 회수
--          AD       구매팀    O           -           O      <- 소싱 요청 회수
--          SU       공급처    O           -           -      (변경 없음)
--
--   [MENU_ID 는 그대로 둔다]
--     화면 경로 / 프로시저 / 뱃지 키가 MENU_ID 를 쓰므로 이름(MENU_NM)만 바꾼다.
--
--   [권한 회수는 DELETE]
--     Z_HUB_MENU_AUTH_SEED.sql 의 DENY 목록에도 같은 두 줄을 추가해 두었다.
--     시드를 다시 돌려도 결과가 같다.
--
--   [주의] Z_HUB_MENU_HSPF 는 HSPLATFORM(운영)에만 있다.
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- 1. 현재 상태 확인 (실행 전)
--------------------------------------------------------------------------------
-- SELECT A.ROLE_CD, M.MENU_ID, M.MENU_NM
--   FROM Z_HUB_MENU_AUTH_HSPF A
--        INNER JOIN Z_HUB_MENU_HSPF M
--          ON M.COMP_ID = A.COMP_ID AND M.MENU_ID = A.MENU_ID
--  WHERE A.COMP_ID = 'HSN'
--    AND A.USE_YN  = 'Y' AND A.READ_YN = 'Y'
--    AND M.USE_YN  = 'Y'
--  ORDER BY A.ROLE_CD, M.SORT_SEQ;
--   -> AD        제품 소개 및 제안 / 소싱 센터 / 승인 관리
--      HUB_TECH  제품 소개 및 제안 / 소싱 센터 / 승인 관리
--      SU        제품 소개 및 제안


--------------------------------------------------------------------------------
-- 2. 메뉴명 변경
--------------------------------------------------------------------------------
UPDATE Z_HUB_MENU_HSPF
   SET MENU_NM     = CASE MENU_ID
                       WHEN 'HUB_WORK'     THEN '소싱'
                       WHEN 'HUB_PRODUCT'  THEN '소싱 현황'
                       WHEN 'HUB_SOURCING' THEN '소싱 요청'
                     END,
       UPDT_USR_ID = 'SYSTEM',
       UPDT_DT     = SYSTIMESTAMP
 WHERE COMP_ID = 'HSN'
   AND MENU_ID IN ('HUB_WORK', 'HUB_PRODUCT', 'HUB_SOURCING');

-- 기대 결과 : 3행


--------------------------------------------------------------------------------
-- 3. 메뉴 권한 회수
--------------------------------------------------------------------------------
DELETE FROM Z_HUB_MENU_AUTH_HSPF
 WHERE COMP_ID = 'HSN'
   AND (   (ROLE_CD = 'HUB_TECH' AND MENU_ID = 'HUB_APPROVAL')
        OR (ROLE_CD = 'AD'       AND MENU_ID = 'HUB_SOURCING') );

-- 기대 결과 : 2행


--------------------------------------------------------------------------------
-- 4. 커밋
--------------------------------------------------------------------------------
COMMIT;


--------------------------------------------------------------------------------
-- 5. 검증 (1번 쿼리 재실행)
--------------------------------------------------------------------------------
--   -> AD        소싱 현황 / 승인 관리
--      HUB_TECH  소싱 현황 / 소싱 요청
--      SU        소싱 현황


--------------------------------------------------------------------------------
-- 6. 롤백
--------------------------------------------------------------------------------
-- UPDATE Z_HUB_MENU_HSPF
--    SET MENU_NM     = CASE MENU_ID
--                        WHEN 'HUB_WORK'     THEN '업무'
--                        WHEN 'HUB_PRODUCT'  THEN '제품 소개 및 제안'
--                        WHEN 'HUB_SOURCING' THEN '소싱 센터'
--                      END,
--        UPDT_USR_ID = 'SYSTEM',
--        UPDT_DT     = SYSTIMESTAMP
--  WHERE COMP_ID = 'HSN'
--    AND MENU_ID IN ('HUB_WORK', 'HUB_PRODUCT', 'HUB_SOURCING');
--
-- INSERT INTO Z_HUB_MENU_AUTH_HSPF
--     (COMP_ID, ROLE_CD, MENU_ID, READ_YN, WRITE_YN, APPR_YN, USE_YN,
--      INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT)
-- SELECT 'HSN', 'HUB_TECH', 'HUB_APPROVAL', 'Y', 'Y', 'N', 'Y', 'SYSTEM', SYSTIMESTAMP, 'SYSTEM', SYSTIMESTAMP FROM DUAL
-- UNION ALL
-- SELECT 'HSN', 'AD',       'HUB_SOURCING', 'Y', 'Y', 'Y', 'Y', 'SYSTEM', SYSTIMESTAMP, 'SYSTEM', SYSTIMESTAMP FROM DUAL;
-- COMMIT;
