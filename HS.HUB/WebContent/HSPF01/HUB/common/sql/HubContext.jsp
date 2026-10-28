<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%@ page import="java.io.PrintWriter"%>
<%--
	화승HUB 공용 세션 컨텍스트

	  사용법 : DB_Connection.jsp 를 include 한 직후, 업무 로직 앞에 include 한다.
	             <%@ include file="/HSPF01/common/DB_Connection.jsp"%>
	             <%@ include file="/HSPF01/HUB/common/sql/HubContext.jsp"%>

	  제공 변수 : HUB_COMP_ID / HUB_USR_ID / HUB_ROLE_CD / HUB_BP_CD / HUB_DEPT_CD

	  왜 필요한가
	    기존 TOT 화면은 V_COMP_ID / V_USR_ID / V_BP_CD 를 화면에서 파라미터로 보내고
	    서버가 그대로 신뢰한다. 공급사 포털이 붙는 이 업무에서는 그대로 쓸 수 없다.
	    파라미터를 조작하면 다른 공급사의 제안을 조회/수정할 수 있기 때문이다.
	    신분(회사/사용자/롤/공급사코드)은 세션과 DB 에서만 확정한다.
	    화면이 보내는 동일 이름 파라미터는 무시한다.

	  세션이 없으면 여기서 JSON 오류를 내려주고 요청을 종료한다.

	  부가 제공 : hubErrMsg(Exception) - 프로시저가 올린 업무 메시지만 뽑아낸다.
--%>
<%!
	/*
	 * 프로시저의 RAISE_APPLICATION_ERROR 메시지를 사용자에게 보여줄 문구로 정리한다.
	 * 드라이버 원문은 "TBR-xxxxx: ... : 제목은 필수입니다." 처럼 앞에 코드가 붙는다.
	 * 업무 메시지(-20001 ~ -20999)만 노출하고, 그 외 DB 오류는 내부 정보를 감춘다.
	 */
	private static final java.util.regex.Pattern HUB_BIZ_ERR =
		java.util.regex.Pattern.compile("-(20\\d{3})");

	private static String hubErrMsg(Exception e) {
		String fallback = "처리 중 오류가 발생했습니다. 관리자에게 문의하세요.";
		if (e == null) return fallback;

		String raw = e.getMessage() == null ? "" : e.getMessage();

		/*
		 * 업무 오류 판정은 메시지 문자열보다 SQLException.getErrorCode() 를 먼저 본다.
		 * 드라이버/버전에 따라 메시지 접두어가 "TBR-20001:" 인지 "-20001:" 인지 다를 수
		 * 있어 문자열만 믿으면 업무 메시지가 통째로 fallback 으로 가려진다.
		 * 에러코드는 RAISE_APPLICATION_ERROR 에 준 번호가 그대로(또는 부호만 바뀌어) 온다.
		 */
		boolean isBiz = false;
		if (e instanceof java.sql.SQLException) {
			int ec = Math.abs(((java.sql.SQLException) e).getErrorCode());
			if (ec >= 20001 && ec <= 20999) {
				isBiz = true;
			}
		}

		java.util.regex.Matcher m = HUB_BIZ_ERR.matcher(raw);
		boolean found = m.find();

		if (!isBiz) {
			if (!found) {
				return fallback;
			}
			int code = Integer.parseInt(m.group(1));
			if (code < 20001 || code > 20999) {
				return fallback;
			}
		}

		/*
		 * 코드 뒤 메시지만 취한다.
		 *   "TBR-20001: 제목은 필수입니다."  ->  "제목은 필수입니다."
		 * 에러코드로만 업무 오류를 판정한 경우(메시지에 번호가 없을 때)는
		 * 마지막 콜론 뒤를 쓰되, 콜론이 없으면 원문을 그대로 쓴다.
		 */
		String msg;
		if (found) {
			msg = raw.substring(m.end());
			int colon = msg.indexOf(':');
			if (colon >= 0) {
				msg = msg.substring(colon + 1);
			}
		} else {
			int colon = raw.lastIndexOf(':');
			msg = colon >= 0 ? raw.substring(colon + 1) : raw;
		}

		int nl = msg.indexOf('\n');
		if (nl >= 0) {
			msg = msg.substring(0, nl);
		}

		msg = msg.trim();
		return msg.length() == 0 ? fallback : msg;
	}

	/*
	 * 날짜 파라미터 정리.
	 *
	 * 프로시저는 TO_TIMESTAMP / TO_DATE 로 문자열을 그대로 변환한다.
	 * 형식이 틀리면 DB 오류가 올라오고, 사용자에게는 "처리 중 오류" 라는
	 * 원인 불명 문구만 보인다. 형식과 실제 존재 여부를 앞에서 확인해
	 * 무엇이 잘못됐는지 알려준다.
	 *
	 * 화면의 datefield 는 정상값만 보내지만 엔드포인트는 직접 호출될 수 있다.
	 * IllegalArgumentException 은 각 JSP 가 사용자 문구로 그대로 내려준다.
	 */
	private static String hubYmd(String s, String label) {
		if (s == null) return "";
		s = s.trim();
		if (s.length() == 0) return "";
		if (s.length() > 10) s = s.substring(0, 10);

		if (!s.matches("^\\d{4}-\\d{2}-\\d{2}$")) {
			throw new IllegalArgumentException(label + " 형식이 올바르지 않습니다. (YYYY-MM-DD)");
		}

		java.text.SimpleDateFormat f = new java.text.SimpleDateFormat("yyyy-MM-dd");
		f.setLenient(false);
		try {
			f.parse(s);
		} catch (java.text.ParseException pe) {
			throw new IllegalArgumentException(label + "이(가) 존재하지 않는 날짜입니다: " + s);
		}
		return s;
	}

	/*
	 * REF CURSOR 를 메타데이터 기준으로 그대로 JSON 배열로 바꾼다.
	 *
	 * 기존 TOT 화면은 subObject.put("컬럼명", rs.getString("컬럼명")) 을 컬럼마다 나열한다.
	 * 프로시저에 컬럼을 추가하면 JSP 도 같이 고쳐야 하고, 빠뜨리면 화면에서 조용히 사라진다.
	 * 커서가 내려주는 컬럼을 그대로 싣는 방식으로 그 실수 자체를 없앤다.
	 */
	private static org.json.simple.JSONArray hubRsToJson(java.sql.ResultSet rs) throws java.sql.SQLException {
		org.json.simple.JSONArray arr = new org.json.simple.JSONArray();
		if (rs == null) return arr;

		java.sql.ResultSetMetaData md = rs.getMetaData();
		int cols = md.getColumnCount();

		String[] names = new String[cols + 1];
		for (int i = 1; i <= cols; i++) {
			String n = md.getColumnLabel(i);
			names[i] = (n == null || n.length() == 0) ? md.getColumnName(i) : n;
		}

		while (rs.next()) {
			org.json.simple.JSONObject row = new org.json.simple.JSONObject();
			for (int i = 1; i <= cols; i++) {
				row.put(names[i], rs.getString(i));
			}
			arr.add(row);
		}
		return arr;
	}

	/* JSON 문자열 값 이스케이프 (수동으로 응답을 만드는 경로용) */
	private static String hubJs(String s) {
		if (s == null) return "";
		StringBuilder sb = new StringBuilder();
		for (int i = 0; i < s.length(); i++) {
			char c = s.charAt(i);
			switch (c) {
				case '"' : sb.append("\\\""); break;
				case '\\': sb.append("\\\\"); break;
				case '\n': sb.append("\\n");  break;
				case '\r': sb.append("\\r");  break;
				case '\t': sb.append("\\t");  break;
				default:
					if (c < 0x20) sb.append(String.format("\\u%04x", (int) c));
					else sb.append(c);
			}
		}
		return sb.toString();
	}
%>
<%
	String HUB_COMP_ID = null;
	String HUB_USR_ID  = null;
	String HUB_ROLE_CD = "";
	String HUB_BP_CD   = "";
	String HUB_DEPT_CD = "";

	{
		Object _sCompId = session.getAttribute("comp_id");
		Object _sUsrId  = session.getAttribute("user_id");

		HUB_COMP_ID = _sCompId == null ? "" : _sCompId.toString().trim();
		HUB_USR_ID  = _sUsrId  == null ? "" : _sUsrId.toString().trim().toUpperCase();

		if (HUB_COMP_ID.length() == 0 || HUB_USR_ID.length() == 0) {
			if (conn != null) try { conn.close(); } catch (SQLException ex) {}
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter _pw = response.getWriter();
			_pw.print("{\"success\":false,\"code\":\"NO_SESSION\",\"message\":\"세션이 만료되었습니다. 다시 로그인해 주세요.\",\"resultList\":[]}");
			_pw.flush();
			_pw.close();
			return;
		}

		/*
		 * DB_Connection.jsp 가 DataSource 조회에 실패하면 conn 이 null 로 남는다.
		 * 그대로 진행하면 아래에서 NullPointerException 이 나고, 이 include 는
		 * 호출 JSP 의 try 블록 밖이라 잡히지 않아 컨테이너 500 HTML 이 나간다.
		 * 화면은 JSON 을 기대하므로 "응답을 해석할 수 없습니다" 라는 엉뚱한 안내를 받는다.
		 * 여기서 JSON 으로 끝낸다.
		 */
		if (conn == null) {
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter _pw = response.getWriter();
			_pw.print("{\"success\":false,\"code\":\"NO_CONN\",\"message\":\"데이터베이스에 연결할 수 없습니다. 관리자에게 문의하세요.\",\"resultList\":[]}");
			_pw.flush();
			_pw.close();
			return;
		}

		PreparedStatement _ps = null;
		ResultSet _rs = null;
		try {
			_ps = conn.prepareStatement(
					"SELECT ROLE_CD, BP_CD, DEPT_CD FROM Z_USR_INFO_HSPF "
					+ " WHERE COMP_ID = ? AND UPPER(USR_ID) = ?");
			_ps.setString(1, HUB_COMP_ID);
			_ps.setString(2, HUB_USR_ID);
			_rs = _ps.executeQuery();

			if (_rs.next()) {
				HUB_ROLE_CD = _rs.getString("ROLE_CD") == null ? "" : _rs.getString("ROLE_CD").trim();
				HUB_BP_CD   = _rs.getString("BP_CD")   == null ? "" : _rs.getString("BP_CD").trim();
				HUB_DEPT_CD = _rs.getString("DEPT_CD") == null ? "" : _rs.getString("DEPT_CD").trim();
			} else {
				if (_rs != null) try { _rs.close(); } catch (SQLException ex) {}
				if (_ps != null) try { _ps.close(); } catch (SQLException ex) {}
				if (conn != null) try { conn.close(); } catch (SQLException ex) {}
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter _pw = response.getWriter();
				_pw.print("{\"success\":false,\"code\":\"NO_USER\",\"message\":\"사용자 정보를 찾을 수 없습니다. 관리자에게 문의하세요.\",\"resultList\":[]}");
				_pw.flush();
				_pw.close();
				return;
			}
		} finally {
			if (_rs != null) try { _rs.close(); } catch (SQLException ex) {}
			if (_ps != null) try { _ps.close(); } catch (SQLException ex) {}
		}
	}
%>
