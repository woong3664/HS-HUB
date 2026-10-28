<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="javax.activation.DataHandler"%>
<%@page import="javax.activation.FileDataSource"%>
<%@page import="javax.mail.internet.MimeUtility"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>

<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@ page import="java.util.Properties"%>
<%@ page import="javax.mail.Message"%>
<%@ page import="javax.mail.Session"%>
<%@ page import="javax.mail.Transport"%>
<%@ page import="javax.mail.internet.InternetAddress"%>
<%@ page import="javax.mail.internet.MimeMessage"%>
<%@ page import="javax.mail.internet.MimeBodyPart"%>
<%@ page import="javax.mail.internet.MimeMultipart"%>
<%@ page import="javax.mail.BodyPart"%>
<%@ page import="javax.mail.Multipart"%>

<%@ page import="java.io.BufferedReader"%>
<%@ page import="java.io.InputStreamReader"%>
<%@ page import="java.net.HttpURLConnection"%>
<%@ page import="java.net.URL"%>
<%@ page import="java.net.URLEncoder"%>

<%@ page import="java.nio.file.Path"%>
<%@ page import="java.io.*"%>
<%@ page import="org.apache.commons.fileupload.FileItem"%>
<%@ page import="com.hsnetw.util.AES256Util"%>
<%@ page import="java.nio.file.LinkOption"%>

<%@ page import="java.util.regex.Matcher"%>
<%@ page import="java.util.regex.Pattern"%>

<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.zip.ZipEntry"%>
<%@ page import="java.util.zip.ZipOutputStream"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	CallableStatement cs2 = null;
	CallableStatement cs3 = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {

		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_MAIN_SERVER_YN = request.getParameter("V_MAIN_SERVER_YN") == null ? "" : request.getParameter("V_MAIN_SERVER_YN");
		String V_BL_NO = request.getParameter("V_BL_NO") == null ? "" : request.getParameter("V_BL_NO");
		String V_BL_DOC_NO = request.getParameter("V_BL_DOC_NO") == null ? "" : request.getParameter("V_BL_DOC_NO");
		String V_EMAIL = request.getParameter("V_EMAIL") == null ? "" : request.getParameter("V_EMAIL");
		String V_MAIL_TITLE = request.getParameter("V_MAIL_TITLE") == null ? "" : request.getParameter("V_MAIL_TITLE");
		String V_MAIL_CONTENT = request.getParameter("V_MAIL_CONTENT") == null ? "" : request.getParameter("V_MAIL_CONTENT");
		String V_SL_CD = request.getParameter("V_SL_CD") == null ? "" : request.getParameter("V_SL_CD");

		if (V_TYPE.equals("REQ")) {
			
			String V_EMAIL_CC = "lhr4558@hsnetw.com,sally@hsnetw.com,youna1235@hsnetw.com,msk@hsnetw.com,sbm616@hsnetw.com,bjg@hsnetw.com";
			
			if (V_SL_CD.equals("E")) {
				V_EMAIL_CC += ",kit@kyung-il.co.kr";
			}
		
			if(V_MAIN_SERVER_YN.equals("N")) {
				V_EMAIL = "yjw@hsnetw.com";
				V_EMAIL_CC = "";
			}
			
			String[] V_EMAIL_ARR = V_EMAIL.split(",");
			String[] V_BL_DOC_NO_ARR = V_BL_DOC_NO.split(",");
			String[] V_BL_NO_ARR = V_BL_NO.split(",");
			
			InternetAddress[] toAddr = new InternetAddress[V_EMAIL_ARR.length];
			
			boolean err = false; 
			for(int i = 0 ; i < V_EMAIL_ARR.length ; i ++){
				//올바른 메일 주소 형식인지 체크
				String regex = "^[a-z0-9A-Z._-]*@[a-z0-9A-Z]*.[a-zA-Z.]*$"; 
				Pattern p = Pattern.compile(regex); 
				Matcher m = p.matcher(V_EMAIL_ARR[i]); 
				if(m.matches()) { 
					err = true; 
					toAddr[i] = new InternetAddress (V_EMAIL_ARR[i]);
				}
			}
			
			if(err){
//	 			System.out.println("유효한 이메일입니다.");
				
				/* long time2 = System.currentTimeMillis();
				SimpleDateFormat dayTime = new SimpleDateFormat("yyyy-MM-dd");
				SimpleDateFormat dayTime2 = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
				String today = dayTime.format(new Date(time2));
				String now = dayTime2.format(new Date(time2)); */

				

				boolean skip = false;
				String client = "";


				String subject = V_MAIL_TITLE;
				String body = V_MAIL_CONTENT;
				
				if(V_MAIN_SERVER_YN.equals("N")) {
					body += "<br><br><span style='color:blue'>TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트</span>";
				}
				
				//아웃룩
				String host = "smtp.office365.com";
				int port = 587;

				final String username = "rpa@hsnetw.com";
				final String password = "ghktmd10$*";

				Properties props = System.getProperties();
				props.put("mail.smtp.host", host);
				props.put("mail.smtp.port", port);
				props.put("mail.smtp.auth", "true");
//	 			props.put("mail.smtp.ssl.enable", "false");
				props.put("mail.smtp.ssl.trust", host);
				props.put("mail.smtp.starttls.enable", "true");

				String recipient = V_EMAIL;
				
				//Session 생성 
				Session session2 = Session.getInstance(props, new javax.mail.Authenticator() {
					String	un	= username;
					String	pw	= password;

					protected javax.mail.PasswordAuthentication getPasswordAuthentication()
					{
						return new javax.mail.PasswordAuthentication(un, pw);
					}
				});
				session2.setDebug(false); //for debug

				Message mimeMessage = new MimeMessage(session2); //MimeMessage 생성 
				mimeMessage.setFrom(new InternetAddress("rpa@hsnetw.com"));
//	 			mimeMessage.setRecipient(Message.RecipientType.TO, new InternetAddress(recipient));
				mimeMessage.setRecipients(Message.RecipientType.TO, toAddr);
				
				if (!V_EMAIL_CC.trim().equals("")) {
					String[] ccList = V_EMAIL_CC.split(",");
					InternetAddress[] ccAddress = new InternetAddress[ccList.length];
					int count = 0;
					for (String cc : ccList) {
						ccAddress[count] = new InternetAddress(cc.trim());
						count++;
					}
					mimeMessage.setRecipients(Message.RecipientType.CC, ccAddress);
				}

				BodyPart messageBodyPart = new MimeBodyPart();
				messageBodyPart.setContent(body, "text/html;charset=UTF-8");

				Multipart multipart = new MimeMultipart();
				multipart.addBodyPart(messageBodyPart);
				
				String filename = "";
				String fakefilename = "";
				String savePath = "/data/M_BL_DOC/";
				String folder = "/data/HSPF01/zip/";
				String filename1 = "";
				
				for(int i = 0 ; i < V_BL_NO_ARR.length ; i ++){
					String sql = ""; 
					sql += " SELECT FILE_IN_SYSTEM_NM, FILE_NM ";
					sql += " FROM M_BL_MST_FILE_TOT_HSPF";
					sql += " WHERE COMP_ID =? AND BL_NO =? ";
	
					pstmt = conn.prepareStatement(sql);
					pstmt.setString(1, V_COMP_ID);
					pstmt.setString(2, V_BL_NO_ARR[i]);
					rs = pstmt.executeQuery();
					
					List<File> files = new ArrayList<>();
	
					while (rs.next()) {
						/* filename = rs.getString("FILE_IN_SYSTEM_NM");
						fakefilename = rs.getString("FILE_NM");
						MimeBodyPart mbp2 = new MimeBodyPart();
						FileDataSource fds = new FileDataSource(savePath + filename); //파일 읽어오기
						mbp2.setDataHandler(new DataHandler(fds)); //파일 첨부
			 			mbp2.setFileName(fakefilename);
			 			mp.addBodyPart(mbp2); */
			 			
			 			filename = rs.getString("FILE_IN_SYSTEM_NM");
						fakefilename = rs.getString("FILE_NM");
			 			
						File file = new File(savePath, filename);
						files.add(file);
					}
					
					long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
					SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
					String time = sdf2.format(new Date(curr));
					filename1 = V_BL_NO_ARR[i] + '_' + time + ".zip";
					File zipFile = new File(folder, filename1);
			        byte[] buf = new byte[4096];
			        
					try {
						ZipOutputStream out1 = new ZipOutputStream(new FileOutputStream(zipFile));
			            for (File file : files) {
			                try (FileInputStream in = new FileInputStream(file)) {
			                    ZipEntry ze = new ZipEntry(file.getName());
			                    out1.putNextEntry(ze);
			 
			                    int len;
			                    while ((len = in.read(buf)) > 0) {
			                        out1.write(buf, 0, len);
			                    }
			 
			                    out1.closeEntry();
			                }
			            }
			        } catch (IOException e) {
						e.printStackTrace();
					}
					
					//filename = rs.getString("FILE_IN_SYSTEM_NM");
					//fakefilename = rs.getString("FILE_NM");
					MimeBodyPart mbp2 = new MimeBodyPart();
					FileDataSource fds = new FileDataSource(folder + filename1); //파일 읽어오기
					mbp2.setDataHandler(new DataHandler(fds)); //파일 첨부
		 			mbp2.setFileName(V_BL_DOC_NO_ARR[i] + ".zip");
		 			//mbp2.setFileName(MimeUtility.encodeText(V_BL_DOC_NO_ARR[i] + ".zip", "euc-kr", "B"));
		 			multipart.addBodyPart(mbp2);
				}

//		 		mimeMessage.setSubject(subject); //제목셋팅 
				mimeMessage.setSubject(MimeUtility.encodeText(subject, "UTF-8", "B")); //제목셋팅 
				mimeMessage.setContent(multipart);
				Transport.send(mimeMessage); //javax.mail.Transport.send() 이용
				
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("메일 전송이 완료되었습니다.");
				pw.flush();
				pw.close();
				
				
			}
			else{
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("부적절한 이메일입니다. 이메일 주소를 확인해주세요.");
				pw.flush();
				pw.close();
			}
		} else if (V_TYPE.equals("FORW")) {
			String sql = "";
			sql += " SELECT BP_NM, BP_EMAIL, BP_CD, BP_CC_EMAIL, USR_NM FROM M_CC_REQ_MAIL_ADDR ";
			sql += " WHERE COMP_ID='" + V_COMP_ID + "' AND BP_TYPE = 'A' ";

			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DTL_CD", rs.getString("BP_EMAIL"));
				subObject.put("DTL_NM", rs.getString("BP_NM"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("USR_NM", rs.getString("USR_NM"));
				subObject.put("BP_CC_EMAIL", rs.getString("BP_CC_EMAIL"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} else if (V_TYPE.equals("GMTS")) {
			String sql = "";
			sql += " SELECT BP_NM, BP_EMAIL, BP_CD, BP_CC_EMAIL, USR_NM FROM M_CC_REQ_MAIL_ADDR ";
			sql += " WHERE COMP_ID='" + V_COMP_ID + "' AND BP_TYPE = 'B' ";

			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DTL_CD", rs.getString("BP_EMAIL"));
				subObject.put("DTL_NM", rs.getString("BP_NM"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("USR_NM", rs.getString("USR_NM"));
				subObject.put("BP_CC_EMAIL", rs.getString("BP_CC_EMAIL"));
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

	} catch (Exception e) {
		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(e.toString());
		pw.flush();
		pw.close();

		e.printStackTrace();
	} finally {
		if (cs != null) try {
			cs.close();
		} catch (SQLException ex) {}
		if (cs2 != null) try {
			cs2.close();
		} catch (SQLException ex) {}
		if (cs3 != null) try {
			cs3.close();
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
	}
%>


