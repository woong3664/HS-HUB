<%@page import="org.apache.commons.lang.StringUtils"%>
<%@page import="java.io.File"%>
<%@page import="org.apache.commons.fileupload.FileItem"%>
<%@page import="java.util.Iterator"%>
<%@page import="java.util.List"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%-- <%@page import="org.apache.commons.fileupload.DiskFileUpload"%> --%>
<%-- <%@page import="org.apache.commons.fileupload.FileUpload"%> --%>
<%@page import="org.apache.commons.fileupload.servlet.ServletFileUpload"%>
<%@page
	import="org.apache.commons.fileupload.servlet.ServletRequestContext"%>
<%@page import="org.apache.commons.fileupload.disk.DiskFileItemFactory"%>
<%@ page import="java.io.*"%>
<%@ page import="java.text.*"%>
<%@ page import="java.lang.*"%>
<%@ page import="java.util.*"%>
<%@ page import="java.net.*"%>
<%@include file="/HSPF01/common/DB_Connection.jsp"%>
<%@ include file="/HSPF01/common/DB_Connection_ERP_TEMP.jsp"%>
<%@page import="java.io.IOException"%>
<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.StandardCopyOption"%>
<%@page import="org.zeroturnaround.zip.ZipUtil"%>
<%@page import="org.zeroturnaround.zip.commons.IOUtils"%>

<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;
	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_BL_NO = request.getParameter("V_BL_NO") == null ? "" : request.getParameter("V_BL_NO");
		String V_SEQ = request.getParameter("V_SEQ") == null ? "" : request.getParameter("V_SEQ");
		//String V_SEQ = "";
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_FILE_NM = request.getParameter("V_FILE_NM") == null ? "" : request.getParameter("V_FILE_NM");
		String V_FILE_IN_SYSTEM_NM = request.getParameter("V_FILE_IN_SYSTEM_NM") == null ? "" : request.getParameter("V_FILE_IN_SYSTEM_NM");

		String V_BL_DOC_NO = request.getParameter("V_BL_DOC_NO") == null ? "" : request.getParameter("V_BL_DOC_NO");

		//		System.out.println(V_FILE_NM);

		/* 파일업로드 */
		if (V_TYPE.equals("I")) {
			// 			if (FileUpload.isMultipartContent(request)) {
			if (ServletFileUpload.isMultipartContent(request)) {
				// 				DiskFileUpload fileUpload = new DiskFileUpload();
				// 				fileUpload.setRepositoryPath("/");
				// 				fileUpload.setSizeMax(100 * 1024 * 1024);
				// 				fileUpload.setSizeThreshold(1024 * 50);
				// 				List items = fileUpload.parseRequest(request);
				// 				Iterator iterator = items.iterator();

				DiskFileItemFactory diskFactory = new DiskFileItemFactory();
				diskFactory.setSizeThreshold(1024 * 50);
				diskFactory.setRepository(new File(System.getProperty("java.io.tmpdir")));
				ServletFileUpload uploadHandler = new ServletFileUpload(diskFactory);
				List<FileItem> items = uploadHandler.parseRequest(request);
				Iterator iterator = items.iterator();

				V_FILE_NM = "";
				V_FILE_IN_SYSTEM_NM = "";

				while (iterator.hasNext()) {
					FileItem item = (FileItem) iterator.next();
					if (!item.isFormField() && item.getSize() > 0) {

						int pos = item.getName().lastIndexOf(".");
						String ext = item.getName().substring(pos);

						long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
						SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
						String time = sdf2.format(new Date(curr));
						V_FILE_NM = item.getName();
						V_FILE_IN_SYSTEM_NM = V_BL_NO + '_' + time + ext;

						// 						System.out.println(V_FILE_IN_SYSTEM_NM);

						//로컬용
						// 						File file = new File("\\\\123.142.124.137\\aiusr\\webapps\\hsnelec\\ROOT\\aireport\\AIViewer55\\HSPF01\\FILEUPLOAD\\" + V_FILE_IN_SYSTEM_NM);

						// 						서버용
						// 						File file = new File("/data/apache/webapps/ROOT/HSPF01_FILE/" + V_FILE_IN_SYSTEM_NM);
						//File file = new File("/data/HSPF01/" + V_FILE_IN_SYSTEM_NM);
						File file = new File("/data/M_BL_DOC/" + V_FILE_IN_SYSTEM_NM);

						request.setAttribute("file", file);
						item.write(file);
						item.delete();

						//System.out.println("V_BL_NO" + V_BL_NO);
						//System.out.println("V_SEQ" + V_SEQ);
						//System.out.println("V_FILE_NM" + V_FILE_NM);
						//System.out.println("V_FILE_IN_SYSTEM_NM" + V_FILE_IN_SYSTEM_NM);
						//System.out.println("V_USR_ID" + V_USR_ID);

						cs = conn.prepareCall("call USP_003_M_BL_MST_FILE_TOT_HSPF(?,?,?,?,?,?,?,?)");
						cs.setString(1, V_TYPE);
						cs.setString(2, V_COMP_ID);
						cs.setString(3, V_BL_NO);
						cs.setString(4, V_SEQ);
						cs.setString(5, V_FILE_NM);
						cs.setString(6, V_FILE_IN_SYSTEM_NM);
						cs.setString(7, V_USR_ID);
						cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
						cs.executeQuery();

						e_cs = e_conn.prepareCall("{call USP_M_BL_DOC_FILE_UPLOAD_ERP(?,?,?,?)}");
						e_cs.setString(1, "I");
						e_cs.setString(2, V_BL_NO);
						e_cs.setString(3, V_SEQ);
						e_cs.setString(4, V_USR_ID);
						e_cs.execute();

						jsonObject.put("success", true);
						PrintWriter pw = response.getWriter();
						pw.print(jsonObject);
						pw.flush();
						pw.close();

					}
				}
			}
			response.setContentType("text/html");
		} 
		else if (V_TYPE.equals("TOT_D")) {
			String[] V_BL_NO_ARR = V_BL_NO.split(",");
			String[] V_BL_DOC_NO_ARR = V_BL_DOC_NO.split(",");
			
			long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
			SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
			String time = sdf2.format(new Date(curr));
			
			String path = "/data/M_BL_DOC/BL_ZIP_" + time; //폴더 경로
			File Folder = new File(path);

			Folder.mkdir();
			
			for(int i = 0; i < V_BL_DOC_NO_ARR.length; i++) {
				String path_sub = "/data/M_BL_DOC/BL_ZIP_" + time + "/" + V_BL_DOC_NO_ARR[i]; //폴더 경로
				File Folder_sub = new File(path_sub);
				
				Folder_sub.mkdir();
				
				String sql = "";
				sql += " SELECT FILE_IN_SYSTEM_NM,FILE_NM FROM M_BL_MST_FILE_TOT_HSPF ";
				sql += " WHERE COMP_ID='" + V_COMP_ID + "' AND BL_NO='" + V_BL_NO_ARR[i] + "'";

				rs = stmt.executeQuery(sql);
				
				while (rs.next()) {
					 File file = new File("/data/M_BL_DOC/" + rs.getString("FILE_IN_SYSTEM_NM"));
					 File newFile = new File("/data/M_BL_DOC/BL_ZIP_" + time + "/" + V_BL_DOC_NO_ARR[i] + "/" + rs.getString("FILE_NM"));
					 Files.copy(file.toPath(), newFile.toPath(), StandardCopyOption.REPLACE_EXISTING);
				}
			}
			
			ZipUtil.pack(new File("/data/M_BL_DOC/BL_ZIP_" + time), new File("/data/M_BL_DOC/BL_ZIP_" + time + ".zip"));
			
			for(int i = 0; i < V_BL_DOC_NO_ARR.length; i++) {
				path = "/data/M_BL_DOC/BL_ZIP_" + time + "/" + V_BL_DOC_NO_ARR[i];
				File deleteFolder = new File(path);
				
				if(deleteFolder.exists()){
					File[] deleteFolderList = deleteFolder.listFiles();
					
					for (int j = 0; j < deleteFolderList.length; j++) {
						deleteFolderList[j].delete(); 
					}
					
					//if(deleteFolderList.length == 0 && deleteFolder.isDirectory()){
						deleteFolder.delete();
					//}
				}
			}
			
			path = "/data/M_BL_DOC/BL_ZIP_" + time;
			File deleteFolder = new File(path);
			deleteFolder.delete();
			
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("BL_ZIP_" + time + ".zip");
			pw.flush();
			pw.close();
		}
		/* 파일다운로드 */
		else if (V_TYPE.equals("D")) {

			//로컬
			// 			String savePath = "\\\\123.142.124.137\\aiusr\\webapps\\hsnelec\\ROOT\\aireport\\AIViewer55\\HSPF01\\FILEUPLOAD\\";

			// 			서버
			// 			String savePath = "/data/apache/webapps/ROOT/HSPF01_FILE/";
			//String savePath = "/data/HSPF01/";
			String savePath = "/data/M_BL_DOC/";

			// 서버에 실제 저장된 파일명
			String filename = V_FILE_IN_SYSTEM_NM;

			// 실제 내보낼 파일명
			String orgfilename = V_FILE_NM;
			
			int pos = filename.lastIndexOf(".");
			String ext = filename.substring(pos);

			InputStream in = null;
			OutputStream os = null;
			File file = null;
			boolean skip = false;
			String client = "";

			try {

				// 파일을 읽어 스트림에 담기
				try {
					file = new File(savePath, filename);
					in = new FileInputStream(file);
				} catch (FileNotFoundException fe) {
					skip = true;
				}

				client = request.getHeader("User-Agent");

				// 파일 다운로드 헤더 지정
				response.reset();
				response.setContentType("application/octet-stream");
				response.setHeader("Content-Description", "JSP Generated Data");

				if (!skip) {

					// IE
					if (client.indexOf("MSIE") != -1) {
						response.setHeader("Content-Disposition", "attachment; filename=" + new String(orgfilename.getBytes("KSC5601"), "ISO8859_1"));

					} else {
						// 한글 파일명 처리
						orgfilename = new String(orgfilename.getBytes("utf-8"), "iso-8859-1");

						response.setHeader("Content-Disposition", "attachment; filename=\"" + orgfilename + "\"");
						response.setHeader("Content-Type", "application/octet-stream; charset=utf-8");
					}

					response.setHeader("Content-Length", "" + file.length());

					out.clear();
					out = pageContext.pushBody();

					os = response.getOutputStream();
					byte b[] = new byte[(int) file.length()];
					int leng = 0;

					while ((leng = in.read(b)) > 0) {
						os.write(b, 0, leng);
					}
				}
				in.close();
				os.close();
				
				if (ext.equals(".zip")) {
					File delete_file = new File("/data/M_BL_DOC/" + V_FILE_IN_SYSTEM_NM);
					delete_file.delete();
				}
				
			} finally {
				if (stmt != null) try {
					stmt.close();
				} catch (SQLException ex) {}
				if (conn != null) try {
					conn.close();
				} catch (SQLException ex) {}
			}

			/*파일목록조회*/
		} else if (V_TYPE.equals("S")) {

			cs = conn.prepareCall("call USP_003_M_BL_MST_FILE_TOT_HSPF(?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);
			cs.setString(2, V_COMP_ID);
			cs.setString(3, V_BL_NO);
			cs.setString(4, "");
			cs.setString(5, "");
			cs.setString(6, "");
			cs.setString(7, "");
			cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(8);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BL_NO", rs.getString("BL_NO"));
				subObject.put("V_SEQ", rs.getString("SEQ"));
				subObject.put("FILE_NM", rs.getString("FILE_NM"));
				subObject.put("FILE_IN_SYSTEM_NM", rs.getString("FILE_IN_SYSTEM_NM"));
				subObject.put("INSRT_DT", rs.getString("INSRT_DT"));
				jsonArray.add(subObject);
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		}
		/*파일삭제*/
		else if (V_TYPE.equals("SYNC")) {

			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");

			if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
				JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

				for (int i = 0; i < jsonAr.size(); i++) {
					HashMap hashMap = (HashMap) jsonAr.get(i);

					V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
					V_BL_NO = hashMap.get("BL_NO") == null ? "" : hashMap.get("BL_NO").toString();
					V_SEQ = hashMap.get("SEQ") == null ? "" : hashMap.get("SEQ").toString();
					V_FILE_NM = hashMap.get("FILE_NM") == null ? "" : hashMap.get("FILE_NM").toString();
					V_FILE_IN_SYSTEM_NM = hashMap.get("FILE_IN_SYSTEM_NM") == null ? "" : hashMap.get("FILE_IN_SYSTEM_NM").toString();

					// 					System.out.println("V_TYPE" + V_TYPE);
					// 					System.out.println("V_BL_NO" + V_BL_NO);
					// 					System.out.println("V_FILE_NM" + V_FILE_NM);
					// 					System.out.println("V_FILE_IN_SYSTEM_NM" + V_FILE_IN_SYSTEM_NM);

					cs = conn.prepareCall("call USP_003_M_BL_MST_FILE_TOT_HSPF(?,?,?,?,?,?,?,?)");
					cs.setString(1, V_TYPE);
					cs.setString(2, V_COMP_ID);
					cs.setString(3, V_BL_NO);
					cs.setString(4, V_SEQ);
					cs.setString(5, V_FILE_NM);
					cs.setString(6, V_FILE_IN_SYSTEM_NM);
					cs.setString(7, "");
					cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();

					e_cs = e_conn.prepareCall("{call USP_M_BL_DOC_FILE_UPLOAD_ERP(?,?,?,?)}");
					e_cs.setString(1, "D");
					e_cs.setString(2, V_BL_NO);
					e_cs.setString(3, V_SEQ);
					e_cs.setString(4, V_USR_ID);
					e_cs.execute();

				}
			} else {
				JSONObject jsondata = JSONObject.fromObject(jsonData);

				V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
				V_BL_NO = jsondata.get("BL_NO") == null ? "" : jsondata.get("BL_NO").toString();
				V_SEQ = jsondata.get("SEQ") == null ? "" : jsondata.get("SEQ").toString();
				V_FILE_NM = jsondata.get("FILE_NM") == null ? "" : jsondata.get("FILE_NM").toString();
				V_FILE_IN_SYSTEM_NM = jsondata.get("FILE_IN_SYSTEM_NM") == null ? "" : jsondata.get("FILE_IN_SYSTEM_NM").toString();

				//System.out.println("DELETE");
				//System.out.println(V_TYPE);
				//System.out.println(V_BL_NO);
				//System.out.println(V_SEQ);
				//System.out.println(V_FILE_NM);
				//System.out.println(V_FILE_IN_SYSTEM_NM);

				cs = conn.prepareCall("call USP_003_M_BL_MST_FILE_TOT_HSPF(?,?,?,?,?,?,?,?)");
				cs.setString(1, V_TYPE);
				cs.setString(2, V_COMP_ID);
				cs.setString(3, V_BL_NO);
				cs.setString(4, V_SEQ);
				cs.setString(5, V_FILE_NM);
				cs.setString(6, V_FILE_IN_SYSTEM_NM);
				cs.setString(7, "");
				cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();

				e_cs = e_conn.prepareCall("{call USP_M_BL_DOC_FILE_UPLOAD_ERP(?,?,?,?)}");
				e_cs.setString(1, "D");
				e_cs.setString(2, V_BL_NO);
				e_cs.setString(3, V_SEQ);
				e_cs.setString(4, V_USR_ID);
				e_cs.execute();

			}
		}

	} catch (Exception e) {
		e.printStackTrace();
	} finally {
		if (cs != null) try {
			cs.close();
		} catch (SQLException ex) {}
		if (rs != null) try {
			rs.close();
		} catch (SQLException ex) {}
		if (stmt != null) try {
			stmt.close();
		} catch (SQLException ex) {}
		if (conn != null) try {
			conn.close();
		} catch (SQLException ex) {}
		if (e_conn != null) try {
			e_conn.close();
		} catch (SQLException ex) {}
	}
%>
