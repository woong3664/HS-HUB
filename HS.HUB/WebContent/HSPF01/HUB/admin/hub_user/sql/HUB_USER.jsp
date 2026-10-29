<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%@ page import="java.io.PrintWriter"%>
<%@ page import="org.json.simple.JSONArray"%>
<%@ page import="org.json.simple.JSONObject"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ include file="/HSPF01/HUB/common/sql/HubContext.jsp"%>
<%--
	사용자 관리 (구매팀 전용)

	  V_TYPE : S         목록           V_GRP(ALL/BUY/TECH/SUPP), V_USE_YN, V_KEYWORD
	           S_BP      공급사 검색    V_KEYWORD
	           CHK_ID    아이디 중복확인 V_USR_ID
	           INSERT    계정 추가      기술팀/공급사만. 초기 비밀번호(1234)로 만든다
	           UPDATE    정보 수정      아이디/권한/부서는 수정하지 않는다
	           RESET_PW  비밀번호 초기화 초기 비밀번호(1234)로 되돌린다

	  권한 그룹 (Z_USR_INFO_HSPF 기준)
	    구매   ROLE_CD = 'AD'  또는  BP_CD = '00000' AND DEPT_CD = '7101' AND USE_YN = 'Y'
	           (7101 부서원은 사용중일 때만 구매팀이다. 사용안함이면 어느 그룹에도 들지 않는다)
	    기술   ROLE_CD = 'HUB_TECH'
	    공급사 ROLE_CD = 'SU'

	  구매팀은 ROLE_CD 하나로 정해지지 않는다. 7101 부서원은 AD_HSPF_SWM / AD_D_S_T 롤을
	  쓰는데 이 롤은 다른 부서도 같이 쓴다. 그래서 메뉴 권한(HubMenuList.jsp)과 이 JSP 모두
	  롤이 아니라 위 조건으로 구매팀을 판정한다.

	  다른 HUB 화면과 달리 프로시저 없이 PreparedStatement 로 처리한다.
	  단일 테이블 CRUD 이고, 비밀번호 해시를 로그인(loginproc.jsp)과 같은 Java 코드로 만들어야 해서다.
--%>
<%!
	private static final String HUB_TECH_BP_CD = "00007";

	/* 로그인과 같은 규칙 : 대문자로 바꾼 뒤 SHA-256 hex */
	private static String hubPwHash(String plain) throws Exception {
		java.security.MessageDigest md = java.security.MessageDigest.getInstance("SHA-256");
		md.update(plain.toUpperCase().getBytes());
		byte[] b = md.digest();
		StringBuilder sb = new StringBuilder();
		for (int i = 0; i < b.length; i++) {
			String hex = Integer.toHexString(0xff & b[i]);
			if (hex.length() == 1) sb.append('0');
			sb.append(hex);
		}
		return sb.toString();
	}

	/* 계정 생성 / 비밀번호 초기화 시 초기 비밀번호 (고정) */
	private static final String HUB_INIT_PW = "1234";

	/* 권한 그룹 판정식. 목록의 GRP_CD 와 필터가 같은 식을 쓰도록 한 곳에 둔다 */
	private static final String HUB_GRP_SQL =
		  " CASE WHEN U.ROLE_CD = 'AD'                              THEN 'BUY'  "
		+ "      WHEN U.ROLE_CD = 'HUB_TECH'                        THEN 'TECH' "
		+ "      WHEN U.ROLE_CD = 'SU'                              THEN 'SUPP' "
		+ "      WHEN U.BP_CD = '00000' AND U.DEPT_CD = '7101' AND U.USE_YN = 'Y' THEN 'BUY' "
		+ " END ";

	private static String hubParam(javax.servlet.http.HttpServletRequest req, String name) {
		String v = req.getParameter(name);
		return v == null ? "" : v.trim();
	}
%>
<%
	request.setCharacterEncoding("utf-8");

	PreparedStatement ps = null;
	ResultSet rs = null;
	boolean txStarted = false;

	try {
		/* ── 구매팀 확인. 메뉴에서 걸러지지만 URL 직접 호출을 막는다 ── */
		{
			ps = conn.prepareStatement(
					"SELECT COUNT(*) FROM Z_USR_INFO_HSPF "
					+ " WHERE COMP_ID = ? AND UPPER(USR_ID) = ? AND USE_YN = 'Y' "
					+ "   AND (ROLE_CD = 'AD' OR (BP_CD = '00000' AND DEPT_CD = '7101'))");
			ps.setString(1, HUB_COMP_ID);
			ps.setString(2, HUB_USR_ID);
			rs = ps.executeQuery();
			int ok = rs.next() ? rs.getInt(1) : 0;
			rs.close(); rs = null;
			ps.close(); ps = null;
			if (ok == 0) {
				throw new IllegalArgumentException("사용자 관리는 구매팀 전용입니다.");
			}
		}

		String V_TYPE    = hubParam(request, "V_TYPE").toUpperCase();
		String V_GRP     = hubParam(request, "V_GRP").toUpperCase();
		String V_USE_YN  = hubParam(request, "V_USE_YN").toUpperCase();
		String V_KEYWORD = hubParam(request, "V_KEYWORD");
		String V_USR_ID  = hubParam(request, "V_USR_ID").toUpperCase();
		String V_USR_NM  = hubParam(request, "V_USR_NM");
		String V_BP_CD   = hubParam(request, "V_BP_CD");
		String V_TEL_NO  = hubParam(request, "V_TEL_NO");
		String V_HAND_TEL = hubParam(request, "V_HAND_TEL");
		String V_EMAIL   = hubParam(request, "V_EMAIL");
		String V_USR_USE_YN = "N".equalsIgnoreCase(hubParam(request, "V_USR_USE_YN")) ? "N" : "Y";

		JSONObject jsonObject = new JSONObject();
		JSONArray jsonArray = new JSONArray();

		if ("S".equals(V_TYPE)) {
			/* ───────── 목록 ───────── */
			StringBuilder sql = new StringBuilder();
			sql.append(" SELECT * FROM (                                                         ");
			sql.append("   SELECT U.USR_ID, U.USR_NM, U.BP_CD, B.BP_NM, U.DEPT_CD, D.DEPT_NM,    ");
			sql.append("          U.ROLE_CD, U.TEL_NO, U.HAND_TEL, U.EMAIL,                      ");
			sql.append("          NVL(U.EMAIL_YN, 'N') AS EMAIL_YN, U.USE_YN,                    ");
			sql.append("          TO_CHAR(U.INSRT_DT, 'YYYY-MM-DD HH24:MI') AS INSRT_DT,         ");
			sql.append("          U.UPDT_USR_ID,                                                 ");
			sql.append("          TO_CHAR(U.UPDT_DT, 'YYYY-MM-DD HH24:MI') AS UPDT_DT,           ");
			sql.append(HUB_GRP_SQL).append(" AS GRP_CD                                            ");
			sql.append("     FROM Z_USR_INFO_HSPF U                                              ");
			sql.append("     LEFT OUTER JOIN B_BIZ_HSPF B                                        ");
			sql.append("       ON B.COMP_ID = U.COMP_ID AND B.BP_CD = U.BP_CD                    ");
			sql.append("     LEFT OUTER JOIN B_DEPT_HSPF D                                       ");
			sql.append("       ON D.COMP_ID = U.COMP_ID AND D.DEPT_CD = U.DEPT_CD                ");
			sql.append("    WHERE U.COMP_ID = ?                                                  ");
			sql.append(" ) T                                                                     ");
			sql.append(" WHERE T.GRP_CD IS NOT NULL                                              ");
			if (!"".equals(V_GRP) && !"ALL".equals(V_GRP)) {
				sql.append(" AND T.GRP_CD = ?                                                    ");
			}
			if ("Y".equals(V_USE_YN) || "N".equals(V_USE_YN)) {
				sql.append(" AND T.USE_YN = ?                                                    ");
			}
			if (V_KEYWORD.length() > 0) {
				sql.append(" AND (UPPER(T.USR_ID) LIKE ? OR T.USR_NM LIKE ? OR T.BP_NM LIKE ?    ");
				sql.append("      OR T.BP_CD LIKE ? OR UPPER(T.EMAIL) LIKE ?)                    ");
			}
			sql.append(" ORDER BY DECODE(T.GRP_CD, 'BUY', 1, 'TECH', 2, 3), T.BP_CD, T.USR_ID   ");

			ps = conn.prepareStatement(sql.toString());
			int p = 1;
			ps.setString(p++, HUB_COMP_ID);
			if (!"".equals(V_GRP) && !"ALL".equals(V_GRP)) {
				ps.setString(p++, V_GRP);
			}
			if ("Y".equals(V_USE_YN) || "N".equals(V_USE_YN)) {
				ps.setString(p++, V_USE_YN);
			}
			if (V_KEYWORD.length() > 0) {
				String kw = "%" + V_KEYWORD + "%";
				String kwU = "%" + V_KEYWORD.toUpperCase() + "%";
				ps.setString(p++, kwU);
				ps.setString(p++, kw);
				ps.setString(p++, kw);
				ps.setString(p++, kw);
				ps.setString(p++, kwU);
			}
			rs = ps.executeQuery();
			jsonArray = hubRsToJson(rs);

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

		} else if ("S_BP".equals(V_TYPE)) {
			/* ───────── 공급사 검색 (공급사 계정 추가/수정용) ───────── */
			ps = conn.prepareStatement(
					"SELECT * FROM ( "
					+ " SELECT B.BP_CD, B.BP_NM, B.BP_REGNO, "
					+ "        (SELECT COUNT(*) FROM Z_USR_INFO_HSPF U "
					+ "          WHERE U.COMP_ID = B.COMP_ID AND U.BP_CD = B.BP_CD AND U.ROLE_CD = 'SU') AS USR_CNT "
					+ "   FROM B_BIZ_HSPF B "
					+ "  WHERE B.COMP_ID = ? "
					+ "    AND B.BIZ_TYPE IN ('S', 'T') "
					+ "    AND NVL(B.USE_YN, 'Y') = 'Y' "
					+ "    AND (B.BP_CD LIKE ? OR B.BP_NM LIKE ? OR REPLACE(B.BP_REGNO, '-', '') LIKE ?) "
					+ "  ORDER BY B.BP_NM ) "
					+ " WHERE ROWNUM <= 200");
			String kw = "%" + V_KEYWORD + "%";
			ps.setString(1, HUB_COMP_ID);
			ps.setString(2, kw);
			ps.setString(3, kw);
			ps.setString(4, "%" + V_KEYWORD.replace("-", "") + "%");
			rs = ps.executeQuery();
			jsonArray = hubRsToJson(rs);

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

		} else if ("CHK_ID".equals(V_TYPE)) {
			/* ───────── 아이디 중복확인 ───────── */
			if (!V_USR_ID.matches("^[A-Z0-9_]{4,30}$")) {
				throw new IllegalArgumentException("아이디는 영문/숫자/_ 4~30자로 입력하세요.");
			}
			ps = conn.prepareStatement(
					"SELECT COUNT(*) FROM Z_USR_INFO_HSPF WHERE COMP_ID = ? AND UPPER(USR_ID) = ?");
			ps.setString(1, HUB_COMP_ID);
			ps.setString(2, V_USR_ID);
			rs = ps.executeQuery();
			int cnt = rs.next() ? rs.getInt(1) : 0;
			if (cnt > 0) {
				throw new IllegalArgumentException("이미 사용 중인 아이디입니다: " + V_USR_ID);
			}
			jsonObject.put("success", true);
			jsonObject.put("message", "사용 가능한 아이디입니다.");
			jsonObject.put("resultList", jsonArray);

		} else if ("INSERT".equals(V_TYPE)) {
			/* ───────── 계정 추가 : 기술팀 / 공급사만 ───────── */
			String roleCd;
			if ("TECH".equals(V_GRP)) {
				roleCd = "HUB_TECH";
				V_BP_CD = HUB_TECH_BP_CD;
			} else if ("SUPP".equals(V_GRP)) {
				roleCd = "SU";
			} else {
				throw new IllegalArgumentException("계정은 기술팀 또는 공급사만 생성할 수 있습니다.");
			}

			if (!V_USR_ID.matches("^[A-Z0-9_]{4,30}$")) {
				throw new IllegalArgumentException("아이디는 영문/숫자/_ 4~30자로 입력하세요.");
			}
			if (V_USR_NM.length() == 0) {
				throw new IllegalArgumentException("이름은 필수입니다.");
			}
			if (V_BP_CD.length() == 0) {
				throw new IllegalArgumentException("공급사를 선택하세요.");
			}

			conn.setAutoCommit(false);
			txStarted = true;

			ps = conn.prepareStatement(
					"SELECT COUNT(*) FROM Z_USR_INFO_HSPF WHERE COMP_ID = ? AND UPPER(USR_ID) = ?");
			ps.setString(1, HUB_COMP_ID);
			ps.setString(2, V_USR_ID);
			rs = ps.executeQuery();
			if (rs.next() && rs.getInt(1) > 0) {
				throw new IllegalArgumentException("이미 사용 중인 아이디입니다: " + V_USR_ID);
			}
			rs.close(); rs = null;
			ps.close(); ps = null;

			ps = conn.prepareStatement(
					"SELECT COUNT(*) FROM B_BIZ_HSPF WHERE COMP_ID = ? AND BP_CD = ?");
			ps.setString(1, HUB_COMP_ID);
			ps.setString(2, V_BP_CD);
			rs = ps.executeQuery();
			if (!rs.next() || rs.getInt(1) == 0) {
				throw new IllegalArgumentException("존재하지 않는 거래처 코드입니다: " + V_BP_CD);
			}
			rs.close(); rs = null;
			ps.close(); ps = null;

			String tempPw = HUB_INIT_PW;

			ps = conn.prepareStatement(
					"INSERT INTO Z_USR_INFO_HSPF "
					+ " (COMP_ID, USR_ID, PASSWORD, USR_NM, BP_CD, TEL_NO, HAND_TEL, EMAIL, EMAIL_YN, "
					+ "  ROLE_CD, USE_YN, QUERY_ALL_YN, PRINT_YN, INSRT_YN, "
					+ "  INSRT_USR_ID, INSRT_DT, UPDT_USR_ID, UPDT_DT) "
					+ " VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'N', ?, 'Y', 'Y', 'Y', 'Y', ?, SYSTIMESTAMP, ?, SYSTIMESTAMP)");
			int p = 1;
			ps.setString(p++, HUB_COMP_ID);
			ps.setString(p++, V_USR_ID);
			ps.setString(p++, hubPwHash(tempPw));
			ps.setString(p++, V_USR_NM);
			ps.setString(p++, V_BP_CD);
			ps.setString(p++, V_TEL_NO);
			ps.setString(p++, V_HAND_TEL);
			ps.setString(p++, V_EMAIL);
			ps.setString(p++, roleCd);
			ps.setString(p++, HUB_USR_ID);
			ps.setString(p++, HUB_USR_ID);
			ps.executeUpdate();

			conn.commit();

			jsonObject.put("success", true);
			jsonObject.put("message", "계정이 생성되었습니다.");
			jsonObject.put("outNo", V_USR_ID);
			jsonObject.put("tempPw", tempPw);
			jsonObject.put("resultList", jsonArray);

		} else if ("UPDATE".equals(V_TYPE) || "RESET_PW".equals(V_TYPE)) {
			/* 대상이 이 화면의 관리 범위(구매/기술/공급사)인지 먼저 본다 */
			ps = conn.prepareStatement(
					"SELECT U.USR_ID, " + HUB_GRP_SQL + " AS GRP_CD "
					+ "  FROM Z_USR_INFO_HSPF U WHERE U.COMP_ID = ? AND UPPER(U.USR_ID) = ?");
			ps.setString(1, HUB_COMP_ID);
			ps.setString(2, V_USR_ID);
			rs = ps.executeQuery();
			String targetId = null;
			String targetGrp = null;
			if (rs.next()) {
				targetId = rs.getString("USR_ID");
				targetGrp = rs.getString("GRP_CD");
			}
			rs.close(); rs = null;
			ps.close(); ps = null;

			if (targetId == null || targetGrp == null) {
				throw new IllegalArgumentException("관리 대상 사용자가 아닙니다: " + V_USR_ID);
			}

			conn.setAutoCommit(false);
			txStarted = true;

			if ("UPDATE".equals(V_TYPE)) {
				/* ───────── 정보 수정 (아이디/권한/부서 제외) ───────── */
				if (V_USR_NM.length() == 0) {
					throw new IllegalArgumentException("이름은 필수입니다.");
				}
				if ("N".equals(V_USR_USE_YN) && V_USR_ID.equals(HUB_USR_ID)) {
					throw new IllegalArgumentException("본인 계정은 사용안함으로 바꿀 수 없습니다.");
				}

				/* 거래처는 공급사 계정만 바꾼다. 구매/기술팀은 소속이 고정이다 */
				boolean bpChange = "SUPP".equals(targetGrp) && V_BP_CD.length() > 0;
				if (bpChange) {
					ps = conn.prepareStatement(
							"SELECT COUNT(*) FROM B_BIZ_HSPF WHERE COMP_ID = ? AND BP_CD = ?");
					ps.setString(1, HUB_COMP_ID);
					ps.setString(2, V_BP_CD);
					rs = ps.executeQuery();
					if (!rs.next() || rs.getInt(1) == 0) {
						throw new IllegalArgumentException("존재하지 않는 거래처 코드입니다: " + V_BP_CD);
					}
					rs.close(); rs = null;
					ps.close(); ps = null;
				}

				ps = conn.prepareStatement(
						"UPDATE Z_USR_INFO_HSPF "
						+ "   SET USR_NM = ?, TEL_NO = ?, HAND_TEL = ?, EMAIL = ?, USE_YN = ?, "
						+ (bpChange ? " BP_CD = ?, " : "")
						+ "       UPDT_USR_ID = ?, UPDT_DT = SYSTIMESTAMP "
						+ " WHERE COMP_ID = ? AND USR_ID = ?");
				int p = 1;
				ps.setString(p++, V_USR_NM);
				ps.setString(p++, V_TEL_NO);
				ps.setString(p++, V_HAND_TEL);
				ps.setString(p++, V_EMAIL);
				ps.setString(p++, V_USR_USE_YN);
				if (bpChange) {
					ps.setString(p++, V_BP_CD);
				}
				ps.setString(p++, HUB_USR_ID);
				ps.setString(p++, HUB_COMP_ID);
				ps.setString(p++, targetId);
				ps.executeUpdate();

				conn.commit();

				jsonObject.put("success", true);
				jsonObject.put("message", "저장되었습니다.");

			} else {
				/* ───────── 비밀번호 초기화 ───────── */
				String tempPw = HUB_INIT_PW;

				ps = conn.prepareStatement(
						"UPDATE Z_USR_INFO_HSPF "
						+ "   SET PASSWORD = ?, UPDT_USR_ID = ?, UPDT_DT = SYSTIMESTAMP "
						+ " WHERE COMP_ID = ? AND USR_ID = ?");
				ps.setString(1, hubPwHash(tempPw));
				ps.setString(2, HUB_USR_ID);
				ps.setString(3, HUB_COMP_ID);
				ps.setString(4, targetId);
				ps.executeUpdate();

				conn.commit();

				jsonObject.put("success", true);
				jsonObject.put("message", "비밀번호가 초기화되었습니다.");
				jsonObject.put("tempPw", tempPw);
			}
			jsonObject.put("outNo", targetId);
			jsonObject.put("resultList", jsonArray);

		} else {
			throw new IllegalArgumentException("알 수 없는 요청입니다.");
		}

		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(jsonObject);
		pw.flush();
		pw.close();

	} catch (IllegalArgumentException ie) {
		if (txStarted && conn != null) try { conn.rollback(); } catch (SQLException ex) {}
		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print("{\"success\":false,\"message\":\"" + hubJs(ie.getMessage()) + "\",\"resultList\":[]}");
		pw.flush();
		pw.close();

	} catch (Exception e) {
		if (txStarted && conn != null) try { conn.rollback(); } catch (SQLException ex) {}
		e.printStackTrace();

		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print("{\"success\":false,\"message\":\"" + hubJs(hubErrMsg(e)) + "\",\"resultList\":[]}");
		pw.flush();
		pw.close();

	} finally {
		if (rs != null) try { rs.close(); } catch (SQLException ex) {}
		if (ps != null) try { ps.close(); } catch (SQLException ex) {}
		if (stmt != null) try { stmt.close(); } catch (SQLException ex) {}
		if (conn != null) {
			try { if (txStarted) conn.setAutoCommit(true); } catch (SQLException ex) {}
			try { conn.close(); } catch (SQLException ex) {}
		}
	}
%>
