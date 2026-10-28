<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.sql.*"%>
<%@ page import="java.io.*"%>
<%@ page import="java.util.*"%>
<%@ page import="java.text.SimpleDateFormat"%>
<%@ page import="org.json.simple.JSONArray"%>
<%@ page import="org.json.simple.JSONObject"%>
<%@ page import="org.apache.commons.fileupload.FileItem"%>
<%@ page import="org.apache.commons.fileupload.FileUpload"%>
<%@ page import="org.apache.commons.fileupload.DiskFileUpload"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ include file="/HSPF01/HUB/common/sql/HubContext.jsp"%>
<%--
	신규 제품 제안 첨부파일 (MSDS / TDS / COA) - 목록 / 업로드 / 다운로드 / 삭제

	  공통 엔드포인트 : /HSPF01/HUB/common/sql/HUB_NP_FILE.jsp
	    신규 제품 제안 / 제안 현황 / 승인 관리 세 화면이 같이 쓴다(Hub.NpFilePanel).
	    화면마다 두지 않는 이유 : 권한 판정이 화면이 아니라 프로시저에 있으므로
	    엔드포인트를 나눌 이유가 없고, 보안 보완이 한 곳에만 있어야 어긋나지 않는다.
	    조회/다운로드 : 공급사는 자사 건, 사내는 작성중 아닌 건
	    등록/삭제     : 작성한 공급사만, 작성중/미접수 상태만

	  hub_product/sql/HUB_PRODUCT_FILE.jsp 와 같은 구조다.

	  프로시저 : USP_HUB_NP_PROP_FILE_HSPF
	  V_TYPE   : S     목록
	             I     업로드 (multipart)
	             D     삭제
	             DOWN  다운로드

	  [기존 파일 JSP 대비 보완한 부분]
	    1) 파일명 정규화 : 경로 구분자를 제거하고 basename 만 쓴다.
	       item.getName() 은 브라우저에 따라 "C:\path\a.pdf" 로 오고,
	       그대로 이어붙이면 업로드 경로를 벗어난 곳에 쓰일 수 있다.
	    2) 확장자 화이트리스트 + 확장자 없는 파일 거절.
	       기존 코드는 lastIndexOf(".") 결과를 검사하지 않아 확장자 없는 파일에서
	       StringIndexOutOfBounds 로 죽는다.
	    3) 다운로드 대상은 DB 에 등록된 행에서만 파일명을 얻는다.
	       화면이 보낸 파일명을 그대로 열지 않는다(경로 조작 차단).
	    4) DB 등록 -> 파일 저장 -> commit 순서. 파일 저장이 실패하면 rollback,
	       commit 이 실패하면 저장된 파일을 지운다. 고아 데이터/고아 파일을 막는다.
--%>
<%!
	/* 업로드 보관 경로. 서버 환경에 맞춰 한 곳만 고친다. */
	private static final String HUB_NP_DIR = "/data/HUB_NP/";

	private static final java.util.Set<String> HUB_ALLOW_EXT =
		new java.util.HashSet<String>(java.util.Arrays.asList(
			"pdf", "doc", "docx", "xls", "xlsx", "ppt", "pptx",
			"jpg", "jpeg", "png", "gif", "bmp",
			"zip", "txt", "csv", "hwp", "hwpx"));

	private static final long HUB_MAX_SIZE = 30L * 1024 * 1024; /* 30MB */

	/* 업로드 원본 파일명에서 경로를 떼고 위험 문자를 정리한다. */
	private static String hubBaseName(String raw) {
		if (raw == null) return "";
		String n = raw.replace('\\', '/');
		int p = n.lastIndexOf('/');
		if (p >= 0) n = n.substring(p + 1);
		n = n.replaceAll("[\\r\\n\\t\\u0000]", "").trim();
		return n;
	}

	private static String hubExt(String fileName) {
		int p = fileName.lastIndexOf('.');
		if (p < 0 || p == fileName.length() - 1) return "";
		return fileName.substring(p + 1).toLowerCase();
	}

	/* 서버 저장명은 우리가 만든다. 사용자 입력이 경로에 섞이지 않게 한다. */
	private static boolean hubSafeSysName(String s) {
		return s != null && s.length() > 0 && s.matches("^[A-Za-z0-9_\\.\\-]+$");
	}
%>
<%
	CallableStatement cs = null;
	ResultSet rs = null;
	boolean txStarted = false;
	File written = null;

	try {
		boolean multipart = FileUpload.isMultipartContent(request);

		/* multipart 요청은 request.getParameter 가 비므로 폼필드를 따로 모은다. */
		Map<String, String> fields = new HashMap<String, String>();
		List<FileItem> uploads = new ArrayList<FileItem>();

		if (multipart) {
			DiskFileUpload fu = new DiskFileUpload();
			fu.setRepositoryPath(System.getProperty("java.io.tmpdir"));
			fu.setSizeMax(HUB_MAX_SIZE);
			fu.setSizeThreshold(64 * 1024);
			fu.setHeaderEncoding("UTF-8");

			/*
			 * setSizeMax 를 넘으면 parseRequest 가 FileUploadException 을 던진다.
			 * 그대로 두면 "처리 중 오류" 라는 원인 불명 문구가 나가서
			 * 사용자는 용량 때문인지 알 수 없다. 여기서 사용자 문구로 바꾼다.
			 * item.getSize() 검사는 파싱 이후라 이 경로를 대신할 수 없다.
			 */
			List items;
			try {
				items = fu.parseRequest(request);
			} catch (org.apache.commons.fileupload.FileUploadException fue) {
				String fm = fue.getMessage() == null ? "" : fue.getMessage();
				if (fue.getClass().getName().indexOf("SizeLimitExceeded") >= 0
						|| fm.indexOf("size") >= 0 || fm.indexOf("limit") >= 0) {
					throw new IllegalArgumentException("파일 크기는 30MB 를 넘을 수 없습니다.");
				}
				throw new IllegalArgumentException("업로드 요청을 처리할 수 없습니다. 파일을 다시 선택해 주세요.");
			}

			for (Iterator it = items.iterator(); it.hasNext();) {
				FileItem item = (FileItem) it.next();
				if (item.isFormField()) {
					fields.put(item.getFieldName(), item.getString("UTF-8"));
				} else if (item.getSize() > 0) {
					uploads.add(item);
				}
			}
		} else {
			request.setCharacterEncoding("utf-8");
		}

		String V_TYPE = multipart
				? (fields.get("V_TYPE") == null ? "" : fields.get("V_TYPE").trim().toUpperCase())
				: (request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE").trim().toUpperCase());
		String V_NP_NO = multipart
				? (fields.get("V_NP_NO") == null ? "" : fields.get("V_NP_NO").trim())
				: (request.getParameter("V_NP_NO") == null ? "" : request.getParameter("V_NP_NO").trim());
		String V_TYPE_CD = multipart
				? (fields.get("V_TYPE_CD") == null ? "" : fields.get("V_TYPE_CD").trim())
				: (request.getParameter("V_TYPE_CD") == null ? "" : request.getParameter("V_TYPE_CD").trim());
		String V_SEQ = multipart
				? (fields.get("V_SEQ") == null ? "" : fields.get("V_SEQ").trim())
				: (request.getParameter("V_SEQ") == null ? "" : request.getParameter("V_SEQ").trim());

		if (V_NP_NO.length() == 0) {
			throw new IllegalArgumentException("신규 제품 제안번호가 없습니다.");
		}

		/* ------------------------------------------------------------------
		   목록
		   ------------------------------------------------------------------ */
		if ("S".equals(V_TYPE)) {
			cs = conn.prepareCall("call USP_HUB_NP_PROP_FILE_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1,  HUB_COMP_ID);
			cs.setString(2,  "S");
			cs.setString(3,  HUB_USR_ID);
			cs.setString(4,  HUB_ROLE_CD);
			cs.setString(5,  HUB_BP_CD);
			cs.setString(6,  V_NP_NO);
			cs.setString(7,  "");
			cs.setString(8,  "");
			cs.setString(9,  "");
			cs.setString(10, "");
			cs.setString(11, "");
			cs.registerOutParameter(12, java.sql.Types.VARCHAR);
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.execute();

			rs = (ResultSet) cs.getObject(13);

			JSONObject jsonObject = new JSONObject();
			jsonObject.put("success", true);
			jsonObject.put("resultList", hubRsToJson(rs));

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		/* ------------------------------------------------------------------
		   다운로드
		     파일명은 반드시 DB 에서 얻는다. 프로시저가 공급사 소유 검증까지 한다.
		   ------------------------------------------------------------------ */
		} else if ("DOWN".equals(V_TYPE)) {
			cs = conn.prepareCall("call USP_HUB_NP_PROP_FILE_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1,  HUB_COMP_ID);
			cs.setString(2,  "S");
			cs.setString(3,  HUB_USR_ID);
			cs.setString(4,  HUB_ROLE_CD);
			cs.setString(5,  HUB_BP_CD);
			cs.setString(6,  V_NP_NO);
			cs.setString(7,  "");
			cs.setString(8,  "");
			cs.setString(9,  "");
			cs.setString(10, "");
			cs.setString(11, "");
			cs.registerOutParameter(12, java.sql.Types.VARCHAR);
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.execute();

			rs = (ResultSet) cs.getObject(13);

			String orgName = null;
			String sysName = null;
			while (rs.next()) {
				if (V_TYPE_CD.equals(rs.getString("TYPE_CD"))
						&& V_SEQ.equals(rs.getString("SEQ"))) {
					orgName = rs.getString("FILE_NAME");
					sysName = rs.getString("FILE_IN_SYSTEM_NM");
					break;
				}
			}

			if (sysName == null || !hubSafeSysName(sysName)) {
				response.sendError(HttpServletResponse.SC_NOT_FOUND, "File not found");
				return;
			}

			File f = new File(HUB_NP_DIR, sysName);
			/* 정규화한 경로가 보관 디렉터리 안에 있는지 다시 확인한다. */
			if (!f.getCanonicalPath().startsWith(new File(HUB_NP_DIR).getCanonicalPath())
					|| !f.exists() || !f.isFile()) {
				response.sendError(HttpServletResponse.SC_NOT_FOUND, "File not found");
				return;
			}

			String client = request.getHeader("User-Agent");
			String dispName;
			if (client != null && (client.indexOf("MSIE") != -1 || client.indexOf("Trident") != -1)) {
				dispName = new String(orgName.getBytes("KSC5601"), "ISO8859_1");
			} else {
				dispName = new String(orgName.getBytes("UTF-8"), "ISO8859_1");
			}

			response.reset();
			response.setContentType("application/octet-stream");
			response.setHeader("Content-Disposition", "attachment; filename=\"" + dispName + "\"");
			response.setHeader("Content-Length", String.valueOf(f.length()));

			InputStream in = null;
			OutputStream os = null;
			try {
				out.clear();
				out = pageContext.pushBody();

				in = new BufferedInputStream(new FileInputStream(f));
				os = response.getOutputStream();

				byte[] buf = new byte[8192];
				int len;
				while ((len = in.read(buf)) > 0) {
					os.write(buf, 0, len);
				}
				os.flush();
			} finally {
				if (in != null) try { in.close(); } catch (IOException ex) {}
			}

		/* ------------------------------------------------------------------
		   업로드
		   ------------------------------------------------------------------ */
		} else if ("I".equals(V_TYPE)) {
			if (!multipart || uploads.isEmpty()) {
				throw new IllegalArgumentException("업로드할 파일이 없습니다.");
			}
			if (V_TYPE_CD.length() == 0) {
				throw new IllegalArgumentException("첨부 구분을 선택하세요.");
			}

			/* Ext 의 파일 필드는 한 번에 1개만 올린다. 첫 항목만 처리한다. */
			FileItem item = uploads.get(0);

			String orgName = hubBaseName(item.getName());
			if (orgName.length() == 0) {
				throw new IllegalArgumentException("파일명을 확인할 수 없습니다.");
			}
			if (orgName.length() > 300) {
				orgName = orgName.substring(orgName.length() - 300);
			}

			String ext = hubExt(orgName);
			if (ext.length() == 0) {
				throw new IllegalArgumentException("확장자가 없는 파일은 첨부할 수 없습니다.");
			}
			if (!HUB_ALLOW_EXT.contains(ext)) {
				throw new IllegalArgumentException("허용되지 않는 파일 형식입니다. (" + ext + ")");
			}
			if (item.getSize() > HUB_MAX_SIZE) {
				throw new IllegalArgumentException("파일 크기는 30MB 를 넘을 수 없습니다.");
			}

			String stamp = new SimpleDateFormat("yyyyMMdd_HHmmssSSS").format(new Date());
			String sysName = V_NP_NO + "_" + V_TYPE_CD + "_" + stamp + "." + ext;
			if (!hubSafeSysName(sysName)) {
				throw new IllegalArgumentException("저장 파일명을 만들 수 없습니다.");
			}

			File dir = new File(HUB_NP_DIR);
			if (!dir.exists() && !dir.mkdirs()) {
				throw new IOException("업로드 디렉터리를 만들 수 없습니다: " + HUB_NP_DIR);
			}

			conn.setAutoCommit(false);
			txStarted = true;

			/* 1) DB 등록 (상태/소유 검증은 프로시저가 한다) */
			cs = conn.prepareCall("call USP_HUB_NP_PROP_FILE_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1,  HUB_COMP_ID);
			cs.setString(2,  "I");
			cs.setString(3,  HUB_USR_ID);
			cs.setString(4,  HUB_ROLE_CD);
			cs.setString(5,  HUB_BP_CD);
			cs.setString(6,  V_NP_NO);
			cs.setString(7,  V_TYPE_CD);
			cs.setString(8,  "");
			cs.setString(9,  orgName);
			cs.setString(10, sysName);
			cs.setString(11, String.valueOf(item.getSize()));
			cs.registerOutParameter(12, java.sql.Types.VARCHAR);
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.execute();

			String outSeq = cs.getString(12);

			/* 2) 파일 저장 */
			File target = new File(dir, sysName);
			item.write(target);
			written = target;
			item.delete();

			/* 3) 커밋 */
			conn.commit();
			written = null;

			JSONObject jsonObject = new JSONObject();
			jsonObject.put("success", true);
			jsonObject.put("message", "첨부가 등록되었습니다.");
			jsonObject.put("outSeq", outSeq == null ? "" : outSeq);
			jsonObject.put("resultList", new JSONArray());

			/*
			 * Ext 의 fileupload form submit 은 응답을 iframe 으로 받으므로
			 * text/html 로 내려야 브라우저가 다운로드로 처리하지 않는다.
			 */
			response.setContentType("text/html; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		/* ------------------------------------------------------------------
		   삭제
		   ------------------------------------------------------------------ */
		} else if ("D".equals(V_TYPE)) {
			if (V_TYPE_CD.length() == 0 || V_SEQ.length() == 0) {
				throw new IllegalArgumentException("삭제할 첨부를 지정하세요.");
			}
			if (!V_SEQ.matches("^\\d{1,5}$")) {
				throw new IllegalArgumentException("첨부 순번이 올바르지 않습니다.");
			}

			/* 지울 실제 파일명을 먼저 확보한다(권한 검증 포함). */
			cs = conn.prepareCall("call USP_HUB_NP_PROP_FILE_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1,  HUB_COMP_ID);
			cs.setString(2,  "S");
			cs.setString(3,  HUB_USR_ID);
			cs.setString(4,  HUB_ROLE_CD);
			cs.setString(5,  HUB_BP_CD);
			cs.setString(6,  V_NP_NO);
			cs.setString(7,  "");
			cs.setString(8,  "");
			cs.setString(9,  "");
			cs.setString(10, "");
			cs.setString(11, "");
			cs.registerOutParameter(12, java.sql.Types.VARCHAR);
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.execute();

			rs = (ResultSet) cs.getObject(13);
			String sysName = null;
			while (rs.next()) {
				if (V_TYPE_CD.equals(rs.getString("TYPE_CD")) && V_SEQ.equals(rs.getString("SEQ"))) {
					sysName = rs.getString("FILE_IN_SYSTEM_NM");
					break;
				}
			}
			rs.close(); rs = null;
			cs.close(); cs = null;

			conn.setAutoCommit(false);
			txStarted = true;

			cs = conn.prepareCall("call USP_HUB_NP_PROP_FILE_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1,  HUB_COMP_ID);
			cs.setString(2,  "D");
			cs.setString(3,  HUB_USR_ID);
			cs.setString(4,  HUB_ROLE_CD);
			cs.setString(5,  HUB_BP_CD);
			cs.setString(6,  V_NP_NO);
			cs.setString(7,  V_TYPE_CD);
			cs.setString(8,  V_SEQ);
			cs.setString(9,  "");
			cs.setString(10, "");
			cs.setString(11, "");
			cs.registerOutParameter(12, java.sql.Types.VARCHAR);
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.execute();

			conn.commit();

			/*
			 * 물리 파일은 커밋 후에 지운다.
			 * 실패해도 업무는 성공으로 본다(고아 파일은 배치로 정리 가능하지만,
			 * DB 만 롤백하면 사용자에게는 지워지지 않은 것으로 보이기 때문).
			 */
			if (sysName != null && hubSafeSysName(sysName)) {
				File f = new File(HUB_NP_DIR, sysName);
				try {
					if (f.getCanonicalPath().startsWith(new File(HUB_NP_DIR).getCanonicalPath())
							&& f.exists() && f.isFile()) {
						f.delete();
					}
				} catch (IOException ex) {
					ex.printStackTrace();
				}
			}

			JSONObject jsonObject = new JSONObject();
			jsonObject.put("success", true);
			jsonObject.put("message", "첨부가 삭제되었습니다.");
			jsonObject.put("resultList", new JSONArray());

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else {
			throw new IllegalArgumentException("처리구분이 올바르지 않습니다.");
		}

	} catch (IllegalArgumentException ie) {
		if (txStarted && conn != null) try { conn.rollback(); } catch (SQLException ex) {}
		if (written != null) { written.delete(); }
		response.setContentType("text/html; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print("{\"success\":false,\"message\":\"" + hubJs(ie.getMessage()) + "\",\"resultList\":[]}");
		pw.flush();
		pw.close();

	} catch (Exception e) {
		if (txStarted && conn != null) try { conn.rollback(); } catch (SQLException ex) {}
		if (written != null) { written.delete(); }
		e.printStackTrace();

		response.setContentType("text/html; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print("{\"success\":false,\"message\":\"" + hubJs(hubErrMsg(e)) + "\",\"resultList\":[]}");
		pw.flush();
		pw.close();

	} finally {
		if (rs != null) try { rs.close(); } catch (SQLException ex) {}
		if (cs != null) try { cs.close(); } catch (SQLException ex) {}
		if (stmt != null) try { stmt.close(); } catch (SQLException ex) {}
		if (conn != null) {
			try { if (txStarted) conn.setAutoCommit(true); } catch (SQLException ex) {}
			try { conn.close(); } catch (SQLException ex) {}
		}
	}
%>
