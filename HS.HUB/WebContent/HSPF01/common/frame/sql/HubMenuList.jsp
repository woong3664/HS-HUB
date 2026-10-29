<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONObject"%>
<%@page import="java.sql.*"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%--
	화승HUB 메뉴 트리 조회
	  - 데이터 원천 : Z_HUB_MENU_HSPF / Z_HUB_MENU_AUTH_HSPF (신규)
	  - 기존 MenuList.jsp(Z_PGM_HSPF + USP_MENU_LIST) 대체
	  - MainView.js 의 MenuStore proxy 가 호출. 확장 노드 id 를 node 파라미터로 전달
--%>
<%
	request.setCharacterEncoding("utf-8");

	PreparedStatement roleStmt = null;
	PreparedStatement menuStmt = null;
	ResultSet roleRs = null;
	ResultSet menuRs = null;

	try {
		String user_id = session.getAttribute("user_id") == null ? "" : (String) session.getAttribute("user_id");
		String comp_id = session.getAttribute("comp_id") == null ? "" : (String) session.getAttribute("comp_id");

		JSONObject jsonObject = new JSONObject();
		JSONArray jsonArray = new JSONArray();

		if (comp_id.equals("") || user_id.equals("")) {
			jsonObject.put("success", false);
			jsonObject.put("children", jsonArray);
			jsonObject.put("message", "세션이 만료되었습니다. 다시 로그인해 주세요.");

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
			return;
		}

		/* 로그인 사용자의 롤 */
		String role_cd = "";
		/*
		 * 구매팀은 롤 하나로 정해지지 않는다(AD 또는 네트웍스 7101 부서).
		 * 7101 부서원의 롤(AD_HSPF_SWM 등)은 다른 부서도 같이 쓰므로 그 롤에 메뉴를 주면 안 된다.
		 * 구매팀이면 가상 롤 HUB_BUYER 의 메뉴 권한을 추가로 본다. (Z_HUB_MENU_USER.sql 참고)
		 */
		String buyer_role_cd = "";
		roleStmt = conn.prepareStatement(
				"SELECT ROLE_CD, BP_CD, DEPT_CD FROM Z_USR_INFO_HSPF WHERE UPPER(USR_ID) = ? AND COMP_ID = ?");
		roleStmt.setString(1, user_id.toUpperCase());
		roleStmt.setString(2, comp_id);
		roleRs = roleStmt.executeQuery();
		if (roleRs.next()) {
			role_cd = roleRs.getString("ROLE_CD");
			if ("AD".equals(role_cd)
					|| ("00000".equals(roleRs.getString("BP_CD")) && "7101".equals(roleRs.getString("DEPT_CD")))) {
				buyer_role_cd = "HUB_BUYER";
			}
		}

		/* 확장 대상 노드. 최초 로드는 TreeStore 의 root id(0) 로 들어온다 */
		String click_node = request.getParameter("node");
		boolean isRoot = (click_node == null || click_node.trim().length() == 0
				|| "0".equals(click_node) || "root".equals(click_node));

		StringBuilder sql = new StringBuilder();
		sql.append(" SELECT M.MENU_ID, M.MENU_NM, M.UP_MENU_ID, M.MENU_LVL, M.SORT_SEQ,          ");
		sql.append("        M.MENU_TYPE, M.MENU_URL, M.ICON_CLS, M.BADGE_KEY, M.READY_YN,        ");
		sql.append("        (SELECT COUNT(*)                                                     ");
		sql.append("           FROM Z_HUB_MENU_HSPF C                                            ");
		sql.append("          WHERE C.COMP_ID    = M.COMP_ID                                     ");
		sql.append("            AND C.UP_MENU_ID = M.MENU_ID                                     ");
		sql.append("            AND C.USE_YN     = 'Y'                                           ");
		sql.append("            AND EXISTS (SELECT 1 FROM Z_HUB_MENU_AUTH_HSPF CA                 ");
		sql.append("                         WHERE CA.COMP_ID = C.COMP_ID                        ");
		sql.append("                           AND CA.MENU_ID = C.MENU_ID                        ");
		sql.append("                           AND CA.ROLE_CD IN (?, ?)                          ");
		sql.append("                           AND CA.USE_YN  = 'Y'                              ");
		sql.append("                           AND CA.READ_YN = 'Y')) AS CHILD_CNT               ");
		sql.append("   FROM Z_HUB_MENU_HSPF M                                                    ");
		sql.append("  WHERE M.COMP_ID = ?                                                        ");
		sql.append("    AND M.USE_YN  = 'Y'                                                      ");
		if (isRoot) {
			sql.append("    AND M.UP_MENU_ID IS NULL                                             ");
		} else {
			sql.append("    AND M.UP_MENU_ID = ?                                                 ");
		}
		/* 본인 권한 메뉴 + 권한 있는 하위를 가진 상위(섹션) 노출 */
		sql.append("    AND ( EXISTS (SELECT 1 FROM Z_HUB_MENU_AUTH_HSPF A                       ");
		sql.append("                   WHERE A.COMP_ID = M.COMP_ID                               ");
		sql.append("                     AND A.MENU_ID = M.MENU_ID                               ");
		sql.append("                     AND A.ROLE_CD IN (?, ?)                                 ");
		sql.append("                     AND A.USE_YN  = 'Y'                                     ");
		sql.append("                     AND A.READ_YN = 'Y')                                    ");
		sql.append("       OR EXISTS (SELECT 1                                                    ");
		sql.append("                    FROM Z_HUB_MENU_HSPF S, Z_HUB_MENU_AUTH_HSPF SA          ");
		sql.append("                   WHERE S.COMP_ID    = M.COMP_ID                            ");
		sql.append("                     AND S.UP_MENU_ID = M.MENU_ID                            ");
		sql.append("                     AND S.USE_YN     = 'Y'                                  ");
		sql.append("                     AND SA.COMP_ID   = S.COMP_ID                            ");
		sql.append("                     AND SA.MENU_ID   = S.MENU_ID                            ");
		sql.append("                     AND SA.ROLE_CD   IN (?, ?)                              ");
		sql.append("                     AND SA.USE_YN    = 'Y'                                  ");
		sql.append("                     AND SA.READ_YN   = 'Y') )                               ");
		sql.append("  ORDER BY M.SORT_SEQ, M.MENU_ID                                             ");

		menuStmt = conn.prepareStatement(sql.toString());

		int p = 1;
		menuStmt.setString(p++, role_cd); // CHILD_CNT
		menuStmt.setString(p++, buyer_role_cd);
		menuStmt.setString(p++, comp_id);
		if (!isRoot) {
			menuStmt.setString(p++, click_node);
		}
		menuStmt.setString(p++, role_cd); // 본인 권한
		menuStmt.setString(p++, buyer_role_cd);
		menuStmt.setString(p++, role_cd); // 하위 권한(섹션)
		menuStmt.setString(p++, buyer_role_cd);

		menuRs = menuStmt.executeQuery();

		while (menuRs.next()) {
			JSONObject subObject = new JSONObject();

			String menuId   = menuRs.getString("MENU_ID");
			String menuType = menuRs.getString("MENU_TYPE");
			String menuUrl  = menuRs.getString("MENU_URL");
			String iconCls  = menuRs.getString("ICON_CLS");
			String badgeKey = menuRs.getString("BADGE_KEY");
			int childCnt    = menuRs.getInt("CHILD_CNT");

			subObject.put("id", menuId);
			subObject.put("text", menuRs.getString("MENU_NM"));
			/* SECTION/MENU 는 클릭해도 탭이 열리지 않도록 기존과 동일하게 '/' 를 준다 */
			subObject.put("url", (menuUrl == null || menuUrl.trim().length() == 0) ? "/" : menuUrl);
			subObject.put("pgm_id", menuId);
			subObject.put("menu_type", menuType);
			subObject.put("menu_lvl", menuRs.getInt("MENU_LVL"));
			subObject.put("ready_yn", menuRs.getString("READY_YN"));

			if (iconCls != null && iconCls.trim().length() > 0) {
				subObject.put("iconCls", iconCls);
			}
			if (badgeKey != null && badgeKey.trim().length() > 0) {
				subObject.put("badge_key", badgeKey);
			}

			if (childCnt > 0) {
				/*
				 * 섹션(홈/업무/협업/관리)을 처음부터 펼쳐서 보여준다.
				 * children 을 같이 내려주지 않으므로 TreeStore 가 섹션마다
				 * node=<MENU_ID> 로 한 번씩 더 조회한다. 섹션이 4개라 부담은 없다.
				 * 접힌 상태로 시작하려면 false 로 바꾸면 된다.
				 */
				subObject.put("expanded", true);
			} else {
				subObject.put("leaf", true);
			}

			jsonArray.add(subObject);
		}

		jsonObject.put("success", true);
		jsonObject.put("children", jsonArray);

		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(jsonObject);
		pw.flush();
		pw.close();

	} catch (Exception e) {
		e.printStackTrace();
	} finally {
		if (menuRs != null) try { menuRs.close(); } catch (SQLException ex) {}
		if (roleRs != null) try { roleRs.close(); } catch (SQLException ex) {}
		if (menuStmt != null) try { menuStmt.close(); } catch (SQLException ex) {}
		if (roleStmt != null) try { roleStmt.close(); } catch (SQLException ex) {}
		if (stmt != null) try { stmt.close(); } catch (SQLException ex) {}
		if (conn != null) try { conn.close(); } catch (SQLException ex) {}
	}
%>
