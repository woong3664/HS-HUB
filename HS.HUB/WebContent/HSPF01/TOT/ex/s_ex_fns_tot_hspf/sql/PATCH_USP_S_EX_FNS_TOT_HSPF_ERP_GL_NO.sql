/* =========================================================================================
 * PATCH : USP_S_EX_FNS_TOT_HSPF - 조회결과에 ERP전표번호(ERP_GL_NO) 추가
 *
 *   대상 : HSPLATFORM.USP_S_EX_FNS_TOT_HSPF  (전체 679 라인 / 아래 4줄만 변경)
 *   목적 : USP_003_A_TEMP_INV_FR_TOT [ERP-IF-6] 에서 S_INV_TEMP_TG_HSPF.ERP_GL_NO 로
 *          UPDATE 해 둔 화승ERP 전표번호를 수출비용마감 화면 4개 탭에서 조회할 수 있게 함.
 *
 *   ※ 이 프로시저는 소스가 형상관리에 없어(DB 에만 존재) 전체 CREATE OR REPLACE 를 만들지 않고
 *     변경할 라인만 특정했다. DB 툴에서 프로시저를 열어 아래 4곳을 그대로 치환하면 된다.
 *     (679 라인을 옮겨적는 과정에서 탭/공백이 뒤틀리면 운영 조회가 통째로 깨지므로 의도적으로 패치 방식 사용)
 *
 *   ※ 반영 순서 : 이 프로시저 먼저 반영 -> 그 다음 S_EX_FNS_TOT_HSPF.jsp / MyPanel1~4.js 배포
 *     (JSP 가 rs.getString("ERP_GL_NO") 를 읽기 때문에 순서가 바뀌면 조회가 실패한다)
 *
 *   매핑테이블(S_INV_TEMP_TG_HSPF) 별칭이 브랜치별로 다르다 :
 *     T1S / T2S -> E        (A_TEMP_GL 이 F)
 *     T3S / T4S -> F        (A_TEMP_GL 이 G)
 *   예외처리(S_INV_EXCEPT_TG_HSPF EX) 마스킹은 기존 TEMP_GL_NO 와 동일하게 맞췄다.
 * ========================================================================================= */


/* ---------------------------------------------------------------------------
 * [1] T1S / T1S_N (관세법인)  : 65 번째 라인
 * --------------------------------------------------------------------------- */
-- AS-IS
            CASE WHEN EX.INV_NO IS NULL THEN F.TEMP_GL_NO ELSE 'NO' END TEMP_GL_NO,
-- TO-BE
            CASE WHEN EX.INV_NO IS NULL THEN F.TEMP_GL_NO ELSE 'NO' END TEMP_GL_NO,
            CASE WHEN EX.INV_NO IS NULL THEN E.ERP_GL_NO ELSE '' END ERP_GL_NO,


/* ---------------------------------------------------------------------------
 * [2] T2S / T2S_N (보험사)  : 107 번째 라인
 * --------------------------------------------------------------------------- */
-- AS-IS
            A.INVOICE_NO, H.DOC_AMT, A.PRM_RATES, A.PRM_AMT, CASE WHEN EX.INV_NO IS NULL THEN F.TEMP_GL_NO ELSE 'NO' END TEMP_GL_NO,
-- TO-BE
            A.INVOICE_NO, H.DOC_AMT, A.PRM_RATES, A.PRM_AMT, CASE WHEN EX.INV_NO IS NULL THEN F.TEMP_GL_NO ELSE 'NO' END TEMP_GL_NO,
            CASE WHEN EX.INV_NO IS NULL THEN E.ERP_GL_NO ELSE '' END ERP_GL_NO,


/* ---------------------------------------------------------------------------
 * [3] T3S / T3S_N (포워딩)  : 178 번째 라인
 * --------------------------------------------------------------------------- */
-- AS-IS
            CASE WHEN EX.INV_NO IS NULL THEN G.TEMP_GL_NO ELSE 'NO' END TEMP_GL_NO,
-- TO-BE
            CASE WHEN EX.INV_NO IS NULL THEN G.TEMP_GL_NO ELSE 'NO' END TEMP_GL_NO,
            CASE WHEN EX.INV_NO IS NULL THEN F.ERP_GL_NO ELSE '' END ERP_GL_NO,


/* ---------------------------------------------------------------------------
 * [4] T4S / T4S_N (글로비스)  : 250 번째 라인
 * --------------------------------------------------------------------------- */
-- AS-IS
            CASE WHEN EX.INV_NO IS NULL THEN G.TEMP_GL_NO ELSE 'NO' END TEMP_GL_NO, A.BL_DOC_NO,
-- TO-BE
            CASE WHEN EX.INV_NO IS NULL THEN G.TEMP_GL_NO ELSE 'NO' END TEMP_GL_NO,
            CASE WHEN EX.INV_NO IS NULL THEN F.ERP_GL_NO ELSE '' END ERP_GL_NO, A.BL_DOC_NO,


/* ---------------------------------------------------------------------------
 * 반영 후 확인용
 * --------------------------------------------------------------------------- */
-- 1) 컴파일 상태
--    SELECT OBJECT_NAME, STATUS FROM ALL_OBJECTS
--    WHERE  OWNER='HSPLATFORM' AND OBJECT_NAME='USP_S_EX_FNS_TOT_HSPF';
--
-- 2) 매핑테이블에 ERP 전표번호가 들어왔는지
--    SELECT BP_TYPE, TEMP_GL_NO, ERP_GL_NO, TEMP_GL_DT, COUNT(*)
--    FROM   S_INV_TEMP_TG_HSPF
--    WHERE  ERP_GL_NO IS NOT NULL
--    GROUP  BY BP_TYPE, TEMP_GL_NO, ERP_GL_NO, TEMP_GL_DT
--    ORDER  BY TEMP_GL_DT DESC;
