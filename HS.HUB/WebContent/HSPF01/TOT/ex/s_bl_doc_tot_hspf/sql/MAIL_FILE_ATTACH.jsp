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
		String V_URL = request.getParameter("V_URL") == null ? "" : request.getParameter("V_URL");
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
		String V_INVOICE_NO = request.getParameter("V_INVOICE_NO") == null ? "" : request.getParameter("V_INVOICE_NO");
		String V_INV_NO = request.getParameter("V_INV_NO") == null ? "" : request.getParameter("V_INV_NO");
		String V_MAIL_ADDR = request.getParameter("V_MAIL_ADDR") == null ? "" : request.getParameter("V_MAIL_ADDR");
		String V_MAIL_CC = request.getParameter("V_MAIL_CC") == null ? "" : request.getParameter("V_MAIL_CC");
		String V_MAIL_TITLE = request.getParameter("V_MAIL_TITLE") == null ? "" : request.getParameter("V_MAIL_TITLE");
		String V_MAIL_CONTENT = request.getParameter("V_MAIL_CONTENT") == null ? "" : request.getParameter("V_MAIL_CONTENT");
		String V_MAIL_FROM = request.getParameter("V_MAIL_FROM") == null ? "" : request.getParameter("V_MAIL_FROM");
		String V_BP_FORWARD = request.getParameter("V_BP_FORWARD") == null ? "" : request.getParameter("V_BP_FORWARD");
		String V_MAIN_SERVER_YN = request.getParameter("V_MAIN_SERVER_YN") == null ? "" : request.getParameter("V_MAIN_SERVER_YN");
		String V_DOC_TYPE = request.getParameter("V_DOC_TYPE") == null ? "" : request.getParameter("V_DOC_TYPE");
		String V_BP_SEQ = request.getParameter("V_BP_SEQ") == null ? "" : request.getParameter("V_BP_SEQ");
		String V_BP_TYPE = request.getParameter("V_BP_TYPE") == null ? "" : request.getParameter("V_BP_TYPE");
		String V_BF_INV_NO = request.getParameter("V_BF_INV_NO") == null ? "" : request.getParameter("V_BF_INV_NO");
		
		//이거 실제로 올릴땐 삭제해야된다~~~~~~~~~~~~~~
		//V_MAIN_SERVER_YN = "N";
		// 이줄~!~!~!~!~!
		
		String V_BP_NM = request.getParameter("V_BP_NM") == null ? "" : request.getParameter("V_BP_NM").toUpperCase();
		String V_INV_DT = request.getParameter("V_INV_DT") == null ? "" : request.getParameter("V_INV_DT").substring(0, 10);

		if (V_TYPE.equals("SEND_I")) {
			String savePath = "/data/S_BL_DOC/";
			String filename = "";
			String fakefilename = "";
			
			String sql = ""; 
			sql += " SELECT FILE_IN_SYSTEM_NM, FILE_NAME ";
			sql += " FROM S_BL_DOC_FILE_TOT_HSPF";
			sql += " WHERE COMP_ID =? AND INV_NO =? AND DOC_TYPE =? AND INV_SEQ=1 ";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, V_COMP_ID);
			pstmt.setString(2, V_INV_NO);
			pstmt.setString(3, "INV");
			rs = pstmt.executeQuery();

			if (rs.next()) {
				filename = rs.getString("FILE_IN_SYSTEM_NM");
				fakefilename = rs.getString("FILE_NAME");
			}

			AES256Util aesUtil = new AES256Util();
			sql = ""; 
			sql += " SELECT EMAIL_PASSWORD ";
			sql += " FROM Z_USR_INFO_HSPF";
			sql += " WHERE USR_ID =? AND EMAIL =?";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, V_USR_ID);
			pstmt.setString(2, V_MAIL_FROM);
			rs = pstmt.executeQuery();

			String rsPassword = "";
			if (rs.next()) {
				rsPassword = rs.getString("EMAIL_PASSWORD");
			}
			
			//MS365
			String host = "smtp.office365.com";
			int port = 587;
// 			final String username = "rpa@hsnetw.com";
// 			final String password = "ghktmd10$*";

			final String username = V_MAIL_FROM;
			final String password = aesUtil.decrypt(rsPassword);

			Properties props = System.getProperties();
			props.put("mail.smtp.host", host);
			props.put("mail.smtp.port", port);
			props.put("mail.smtp.auth", "true");
			props.put("mail.smtp.ssl.enable", "false");
			props.put("mail.smtp.ssl.trust", host);
// 			props.put("mail.debug.auth", "true");
			props.put("mail.smtp.starttls.enable", "true"); //MS365
			
			Session session2 = Session.getInstance(props, new javax.mail.Authenticator() {
				String	id	= username;
				String	pw	= password;

				protected javax.mail.PasswordAuthentication getPasswordAuthentication()
				{
					return new javax.mail.PasswordAuthentication(id, pw);
				}
			});
			String subject = V_MAIL_TITLE;
			String body = V_MAIL_CONTENT;

			MimeMessage message = new MimeMessage(session2);
			message.setFrom(new InternetAddress(V_MAIL_FROM));

			String[] recipientList = V_MAIL_ADDR.split(",");
			InternetAddress[] recipientAddress = new InternetAddress[recipientList.length];
			int count = 0;
			for (String recipient : recipientList) {
				recipientAddress[count] = new InternetAddress(recipient.trim());
				count++;

				cs = conn.prepareCall("call USP_B_H_INV_MAIL_ADDR(?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE); //V_TYPE
				cs.setString(3, V_BP_CD);//V_BP_CD
				cs.setString(4, V_BP_FORWARD);//V_BP_FORWARD
				cs.setString(5, recipient.trim());//V_BP_EMAIL
				cs.setString(6, "");//V_BP_NAME
				cs.setString(7, "TO");//V_SEND_TYPE
				cs.setString(8, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			message.setRecipients(Message.RecipientType.TO, recipientAddress);

			if (!V_MAIL_CC.trim().equals("")) {
				String[] ccList = V_MAIL_CC.split(",");
				InternetAddress[] ccAddress = new InternetAddress[ccList.length];
				count = 0;
				for (String cc : ccList) {
					ccAddress[count] = new InternetAddress(cc.trim());
					count++;

					cs = conn.prepareCall("call USP_B_H_INV_MAIL_ADDR(?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE); //V_TYPE
					cs.setString(3, V_BP_CD);//V_BP_CD
					cs.setString(4, V_BP_FORWARD);//V_BP_FORWARD
					cs.setString(5, cc.trim());//V_BP_EMAIL
					cs.setString(6, "");//V_BP_NAME
					cs.setString(7, "CC");//V_SEND_TYPE
					cs.setString(8, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
				message.setRecipients(Message.RecipientType.CC, ccAddress);
			}

			InternetAddress[] bccMailAddr = { new InternetAddress(V_MAIL_FROM) };
			message.setRecipients(Message.RecipientType.BCC, bccMailAddr);

			message.setSubject(subject);

			BodyPart mbp1 = new MimeBodyPart();
			mbp1.setContent(body, "text/html;charset=UTF-8");

			MimeBodyPart mbp2 = new MimeBodyPart();
			FileDataSource fds = new FileDataSource(savePath + filename); //파일 읽어오기
			mbp2.setDataHandler(new DataHandler(fds)); //파일 첨부
			//밑에 두줄 둘 중 하나 주석했다가 하는중...왜자꾸 바뀌지?
 			mbp2.setFileName(MimeUtility.encodeText(fakefilename, "euc-kr", "B"));
 			// mbp2.setFileName(fakefilename);
			// [파일처리 끝]

			message.setSubject(MimeUtility.encodeText(subject, "euc-kr", "B"));
			Multipart mp = new MimeMultipart();
			mp.addBodyPart(mbp1);
			mp.addBodyPart(mbp2);

			message.setContent(mp);
			Transport.send(message);

		} else if (V_TYPE.equals("FORWARD")) {
			String sql = "";
			sql += " SELECT DISTINCT BP_FORWARD FROM B_H_INV_MAIL_ADDR ";
			sql += " WHERE USER_ID='" + V_USR_ID + "' AND BP_CD = '" + V_BP_CD + "' AND COMP_ID = 'HSN' ";

			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DTL_CD", rs.getString("BP_FORWARD"));
				subObject.put("DTL_NM", rs.getString("BP_FORWARD"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} else if (V_TYPE.equals("ADDR")) {
			String sql = "";
			sql += " SELECT BP_NAME, BP_EMAIL FROM B_H_INV_MAIL_ADDR ";
			sql += " WHERE USER_ID='" + V_USR_ID + "' AND BP_CD = '" + V_BP_CD + "' AND COMP_ID = 'HSN' AND BP_FORWARD = '" + V_BP_FORWARD + "' AND SEND_TYPE = 'TO'";

			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DTL_CD", rs.getString("BP_EMAIL"));
				subObject.put("DTL_NM", rs.getString("BP_NAME"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} else if (V_TYPE.equals("CC")) {
			String sql = "";
			sql += " SELECT BP_NAME, BP_EMAIL FROM B_H_INV_MAIL_ADDR ";
			sql += " WHERE USER_ID='" + V_USR_ID + "' AND BP_CD = '" + V_BP_CD + "' AND COMP_ID = 'HSN' AND BP_FORWARD = '" + V_BP_FORWARD + "' AND SEND_TYPE = 'CC'";

			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DTL_CD", rs.getString("BP_EMAIL"));
				subObject.put("DTL_NM", rs.getString("BP_NAME"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} else if (V_TYPE.equals("BP")) {
			String sql = "";
			sql += " SELECT BP_CD, BP_NM, EMAIL, EMAIL_CC FROM S_INV_BIZ_HSPF ";
			sql += " WHERE BP_TYPE='" + V_BP_TYPE + "' AND COMP_ID = 'HSN' ";

			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("EMAIL", rs.getString("EMAIL"));
				subObject.put("EMAIL_CC", rs.getString("EMAIL_CC"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} else if (V_TYPE.equals("SAVE")) {
			cs = conn.prepareCall("call USP_B_H_INV_MAIL_ADDR(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE); //V_TYPE
			cs.setString(3, V_BP_CD);//V_BP_CD
			cs.setString(4, V_BP_TYPE);//V_BP_TYPE
			cs.setString(5, V_MAIL_ADDR);//V_MAIL_ADDR
			cs.setString(6, V_MAIL_CC);//V_MAIL_CC
			cs.setString(7, "");//V_SEND_TYPE
			cs.setString(8, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} else if (V_TYPE.equals("CFM")) {
			
			if (V_BF_INV_NO.equals("")) {
			
			long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
			SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
			String time = sdf2.format(new Date(curr));

			String newFileName = V_INVOICE_NO+"_INV_"+time;
			String cvtFileName = V_INVOICE_NO+"_INV_"+time;
			
			BufferedReader b_in = null;
			URL obj = new URL(V_URL + "&reportMode=PDF&clientURIEncoding=euc-kr&reportParams=pdfserversave:true,pdfEditable:true,savename:/data/apache/webapps/ROOT/aireport/tot_pdf/" + cvtFileName); // 호출할 url
			HttpURLConnection con = (HttpURLConnection) obj.openConnection();
			con.setRequestMethod("GET");
			b_in = new BufferedReader(new InputStreamReader(con.getInputStream(), "euc-kr"));

			String filename = newFileName + ".pdf";
			
			Path filePath = Paths.get("/data/tot_pdf/" + filename);
		    Path filePathToMove = Paths.get("/data/S_BL_DOC/" + filename);
		    boolean pathExists = Files.exists(filePath, new LinkOption[] {LinkOption.NOFOLLOW_LINKS});
		    if(pathExists == true) {
		    	Files.move(filePath, filePathToMove);
		    }
		    
		    String fakefile_nm = "IV/PK_" + V_INVOICE_NO + ".pdf";
			
			cs = conn.prepareCall("call USP_S_BL_DOC_FILE_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, "CFM");
			cs.setString(3, V_INV_NO);
			cs.setString(4, "");
			cs.setString(5, "INV");
			cs.setString(6, fakefile_nm);
			cs.setString(7, filename);
			cs.setString(8, V_USR_ID);
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			
			if(V_DOC_TYPE.equals("C")) {
				
				String V_BP_ALIAS = "";
				String V_EMAIL = "";
				
				V_EMAIL += "lsj@hsnetw.com,";
				
				String sql = ""; 
				sql += " SELECT B.EMAIL, B.EMAIL_CC "; 
				sql += " FROM S_INV_PT_HDR_TOT_HSPF A ";
				sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF B ";
				sql += " ON A.COMP_ID = B.COMP_ID ";
				sql += " AND A.S_BP_CD = B.BP_CD ";
				sql += " AND B.BP_TYPE = 'D' ";
				sql += " WHERE A.INV_NO = '" + V_INV_NO + "' "; 
				sql += " AND A.COMP_ID='HSN' ";

				rs = stmt.executeQuery(sql);

				while (rs.next()) {
					if(rs.getString("EMAIL_CC") != null) { 
						V_EMAIL += rs.getString("EMAIL_CC") + ",";
					}
				}
				
				if(V_MAIN_SERVER_YN.equals("N")) {
					V_EMAIL = "yjw@hsnetw.com";
				}
				
				sql = ""; 
				sql += " SELECT BP_ALIAS "; 
				sql += " FROM B_BIZ_TRADE_INFO ";
				sql += " WHERE BP_CD = '" + V_BP_CD + "' "; 
				sql += " AND BP_SEQ = " + V_BP_SEQ + " "; 
				sql += " AND COMP_ID='HSN' ";

				rs = stmt.executeQuery(sql);

				while (rs.next()) {
					if(rs.getString("BP_ALIAS") != null) { 
						V_BP_ALIAS = rs.getString("BP_ALIAS");
					}
				}
				
				String[] V_EMAIL_ARR = V_EMAIL.split(",");
				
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
					
					long time2 = System.currentTimeMillis();
					SimpleDateFormat dayTime = new SimpleDateFormat("yyyy-MM-dd");
					SimpleDateFormat dayTime2 = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
					String today = dayTime.format(new Date(time2));
					String now = dayTime2.format(new Date(time2));

					boolean skip = false;
					String client = "";
					String subject = "";
					if(V_BP_ALIAS.equals("")) {
						subject = V_BP_NM + " 선적서류공유 확정 완료";
					} else {
						subject = V_BP_ALIAS + " 선적서류공유 확정 완료";
					}
					
					String body = "";
					body += "<SPAN style=\"FONT-SIZE: 14pt\"> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> ) 에 접속하시어 해당 인보이스 BL 등록 진행하여 주십시오.</SPAN>";
					body += "<br><br>";
					body += "<br><SPAN style=\"FONT-SIZE: 14pt\">" + " 인보이스관리번호 :  "  + V_INV_NO + ", 인보이스번호 :  "  + V_INVOICE_NO + "가 포워딩,관세법인,보험사에 의해 확정되었습니다. </SPAN>";
					body += "<br><br><span style='color:red'>본 E-MAIL은 발신전용으로 수신이 불가합니다.</span>";
					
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
//		 			props.put("mail.smtp.ssl.enable", "false");
					props.put("mail.smtp.ssl.trust", host);
					props.put("mail.smtp.starttls.enable", "true");
					//로컬에서만
					//props.put("mail.smtp.ssl.protocols", "TLSv1.2");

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
//		 			mimeMessage.setRecipient(Message.RecipientType.TO, new InternetAddress(recipient));
					mimeMessage.setRecipients(Message.RecipientType.TO, toAddr);

					BodyPart messageBodyPart = new MimeBodyPart();
					messageBodyPart.setContent(body, "text/html;charset=UTF-8");

					Multipart multipart = new MimeMultipart();
					multipart.addBodyPart(messageBodyPart);

//			 		mimeMessage.setSubject(subject); //제목셋팅 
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
			} else {
				
				String sql = ""; 
				sql += " SELECT B.EMAIL, B.EMAIL_CC "; 
				sql += " FROM S_INV_PT_HDR_TOT_HSPF A ";
				sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF B ";
				sql += " ON A.COMP_ID = B.COMP_ID ";
				sql += " AND A.FORW_BP_CD = B.BP_CD ";
				sql += " AND B.BP_TYPE = 'A' ";
				sql += " WHERE A.INV_NO = '" + V_INV_NO + "' "; 
				sql += " AND A.COMP_ID='HSN' ";
				sql += " UNION ALL ";
				sql += " SELECT B.EMAIL, B.EMAIL_CC "; 
				sql += " FROM S_INV_PT_HDR_TOT_HSPF A ";
				sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF B ";
				sql += " ON A.COMP_ID = B.COMP_ID ";
				sql += " AND A.INS_BP_CD = B.BP_CD ";
				sql += " AND B.BP_TYPE = 'B' ";
				sql += " WHERE A.INV_NO = '" + V_INV_NO + "' "; 
				sql += " AND A.COMP_ID='HSN' ";
				sql += " UNION ALL ";
				sql += " SELECT B.EMAIL, B.EMAIL_CC "; 
				sql += " FROM S_INV_PT_HDR_TOT_HSPF A ";
				sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF B ";
				sql += " ON A.COMP_ID = B.COMP_ID ";
				sql += " AND A.GMTS_BP_CD = B.BP_CD ";
				sql += " AND B.BP_TYPE = 'C' ";
				sql += " WHERE A.INV_NO = '" + V_INV_NO + "' "; 
				sql += " AND A.COMP_ID='HSN' ";
			
				rs = stmt.executeQuery(sql);
				
				String V_EMAIL = "";
				String V_EMAIL_CC = "";
			
				while (rs.next()) {
					if(rs.getString("EMAIL") != null) { 
						V_EMAIL += rs.getString("EMAIL") + ",";
					}
					if(rs.getString("EMAIL_CC") != null) { 
						V_EMAIL_CC += rs.getString("EMAIL_CC") + ",";
					}
				}
				
				if(V_MAIN_SERVER_YN.equals("N")) {
					V_EMAIL = "yjw@hsnetw.com";
					V_EMAIL_CC = "";
				}
				
				String[] V_EMAIL_ARR = V_EMAIL.split(",");
				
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
					
					long time2 = System.currentTimeMillis();
					SimpleDateFormat dayTime = new SimpleDateFormat("yyyy-MM-dd");
					SimpleDateFormat dayTime2 = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
					String today = dayTime.format(new Date(time2));
					String now = dayTime2.format(new Date(time2));
	
					
	
					boolean skip = false;
					String client = "";
	
	
					String subject = "화승네트웍스 IV/PK 생성";
					//subject = "테스트 메일입니다. 실제 발주X, 메일 내용 형식만 확인요망" ;
					String body = "";
	
					body += "<SPAN style=\"FONT-SIZE: 14pt\"> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> ) 에 접속하시어 하기 인보이스/패킹에 필요한 서류를 첨부하여 주십시오 </SPAN>";
					body += "<br><br>";
					body += "<br><SPAN style=\"FONT-SIZE: 14pt\">" + "인보이스 번호 :  "  + V_INVOICE_NO + ", 요청일자 :  " + today + "  인보이스가 생성되었습니다. </SPAN>";
					body += "<br><br><span style='color:red'>본 E-MAIL은 발신전용으로 수신이 불가합니다.</span>";
					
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
					//로컬에서만
					//props.put("mail.smtp.ssl.protocols", "TLSv1.2");
	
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
			}
			} else {
				long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
				SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
				String time = sdf2.format(new Date(curr));

				String newFileName = V_INVOICE_NO+"_INV_"+time;
				String cvtFileName = V_INVOICE_NO+"_INV_"+time;
				
				BufferedReader b_in = null;
				URL obj = new URL(V_URL + "&reportMode=PDF&clientURIEncoding=euc-kr&reportParams=pdfserversave:true,pdfEditable:true,savename:/data/apache/webapps/ROOT/aireport/tot_pdf/" + cvtFileName); // 호출할 url
				HttpURLConnection con = (HttpURLConnection) obj.openConnection();
				con.setRequestMethod("GET");
				b_in = new BufferedReader(new InputStreamReader(con.getInputStream(), "euc-kr"));

				String filename = newFileName + ".pdf";
				
				
				
				//사유서
				String newFileName2 = V_INVOICE_NO+"_INV_R_"+time;
				String cvtFileName2 = V_INVOICE_NO+"_INV_R_"+time;
				String v_url2= "http://aireport.hsnetw.com/aireport/on_server/S_BL_R_DOC_HSPF.jsp?V_INV_NO=" + V_INV_NO;
				
				BufferedReader b_in2 = null;
				URL obj2 = new URL(v_url2 + "&reportMode=PDF&clientURIEncoding=euc-kr&reportParams=pdfserversave:true,pdfEditable:true,savename:/data/apache/webapps/ROOT/aireport/tot_pdf/" + cvtFileName2); // 호출할 url
				HttpURLConnection con2 = (HttpURLConnection) obj2.openConnection();
				con2.setRequestMethod("GET");
				b_in2 = new BufferedReader(new InputStreamReader(con2.getInputStream(), "euc-kr"));

				String filename2 = newFileName2 + ".pdf";
				
				//계약서
				String newFileName3 = V_INVOICE_NO+"_INV_PO_"+time;
				String cvtFileName3 = V_INVOICE_NO+"_INV_PO_"+time;
				String v_url3= "http://aireport.hsnetw.com/aireport/on_server/S_BL_PO_DOC_HSPF.jsp?V_INV_NO=" + V_INV_NO;
				
				BufferedReader b_in3 = null;
				URL obj3 = new URL(v_url3 + "&reportMode=PDF&clientURIEncoding=euc-kr&reportParams=pdfserversave:true,pdfEditable:true,savename:/data/apache/webapps/ROOT/aireport/tot_pdf/" + cvtFileName3); // 호출할 url
				HttpURLConnection con3 = (HttpURLConnection) obj3.openConnection();
				con3.setRequestMethod("GET");
				b_in3 = new BufferedReader(new InputStreamReader(con3.getInputStream(), "euc-kr"));

				String filename3 = newFileName3 + ".pdf";
				
				
				
				Path filePath = Paths.get("/data/tot_pdf/" + filename);
			    Path filePathToMove = Paths.get("/data/S_BL_DOC/" + filename);
			    boolean pathExists = Files.exists(filePath, new LinkOption[] {LinkOption.NOFOLLOW_LINKS});
			    if(pathExists == true) {
			    	Files.move(filePath, filePathToMove);
			    }
			    
			    String fakefile_nm = "IV/PK_" + V_INVOICE_NO + ".pdf";
				
				cs = conn.prepareCall("call USP_S_BL_DOC_FILE_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);
				cs.setString(2, "CFM");
				cs.setString(3, V_INV_NO);
				cs.setString(4, "");
				cs.setString(5, "INV");
				cs.setString(6, fakefile_nm);
				cs.setString(7, filename);
				cs.setString(8, V_USR_ID);
				cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
				
				String sql = ""; 
				sql += " SELECT A.FILE_NAME, A.FILE_IN_SYSTEM_NM "; 
				sql += " FROM S_BL_DOC_FILE_TOT_HSPF A ";
				sql += " WHERE A.INV_NO = '" + V_BF_INV_NO + "' "; 
				sql += " AND A.COMP_ID='HSN' ";
				sql += " AND A.INV_SEQ=1 ";
				sql += " AND A.DOC_TYPE='INV' ";

				rs = stmt.executeQuery(sql);
				
				String bf_inv_file_nm = "";
				String bf_inv_file_system_nm = "";

				if (rs.next()) {
					bf_inv_file_nm = rs.getString("FILE_NAME");
					bf_inv_file_system_nm = rs.getString("FILE_IN_SYSTEM_NM");
				}
				
				
				if(V_DOC_TYPE.equals("C")) {
					
					String V_BP_ALIAS = "";
					String V_EMAIL = "";
					
					V_EMAIL += "lsj@hsnetw.com,";
					
					sql = ""; 
					sql += " SELECT B.EMAIL, B.EMAIL_CC "; 
					sql += " FROM S_INV_PT_HDR_TOT_HSPF A ";
					sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF B ";
					sql += " ON A.COMP_ID = B.COMP_ID ";
					sql += " AND A.S_BP_CD = B.BP_CD ";
					sql += " AND B.BP_TYPE = 'D' ";
					sql += " WHERE A.INV_NO = '" + V_INV_NO + "' "; 
					sql += " AND A.COMP_ID='HSN' ";

					rs = stmt.executeQuery(sql);

					while (rs.next()) {
						if(rs.getString("EMAIL_CC") != null) { 
							V_EMAIL += rs.getString("EMAIL_CC") + ",";
						}
					}
					
					if(V_MAIN_SERVER_YN.equals("N")) {
						V_EMAIL = "yjw@hsnetw.com";
					}
					
					sql = ""; 
					sql += " SELECT BP_ALIAS "; 
					sql += " FROM B_BIZ_TRADE_INFO ";
					sql += " WHERE BP_CD = '" + V_BP_CD + "' "; 
					sql += " AND BP_SEQ = " + V_BP_SEQ + " "; 
					sql += " AND COMP_ID='HSN' ";

					rs = stmt.executeQuery(sql);

					while (rs.next()) {
						if(rs.getString("BP_ALIAS") != null) { 
							V_BP_ALIAS = rs.getString("BP_ALIAS");
						}
					}
					
					String[] V_EMAIL_ARR = V_EMAIL.split(",");
					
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
						
						long time2 = System.currentTimeMillis();
						SimpleDateFormat dayTime = new SimpleDateFormat("yyyy-MM-dd");
						SimpleDateFormat dayTime2 = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
						String today = dayTime.format(new Date(time2));
						String now = dayTime2.format(new Date(time2));

						boolean skip = false;
						String client = "";
						String subject = "";
						if(V_BP_ALIAS.equals("")) {
							subject = V_BP_NM + " 선적서류공유 정정 건 확정 완료";
						} else {
							subject = V_BP_ALIAS + " 선적서류공유 정정 건 확정 완료";
						}
						
						String body = "";
						body += "<SPAN style=\"FONT-SIZE: 14pt\"> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> ) 에 접속하시어 해당 인보이스 BL 등록 진행하여 주십시오.</SPAN>";
						body += "<br><br>";
						body += "<br><SPAN style=\"FONT-SIZE: 14pt\">" + " [정정 건] 인보이스관리번호 :  "  + V_INV_NO + ", 인보이스번호 :  "  + V_INVOICE_NO + "가 포워딩,관세법인,보험사에 의해 확정되었습니다. </SPAN>";
						body += "<br><br><span style='color:red'>본 E-MAIL은 발신전용으로 수신이 불가합니다.</span>";
						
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
//			 			props.put("mail.smtp.ssl.enable", "false");
						props.put("mail.smtp.ssl.trust", host);
						props.put("mail.smtp.starttls.enable", "true");
						//로컬에서만
						//props.put("mail.smtp.ssl.protocols", "TLSv1.2");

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
//			 			mimeMessage.setRecipient(Message.RecipientType.TO, new InternetAddress(recipient));
						mimeMessage.setRecipients(Message.RecipientType.TO, toAddr);

						BodyPart messageBodyPart = new MimeBodyPart();
						messageBodyPart.setContent(body, "text/html;charset=UTF-8");

						Multipart multipart = new MimeMultipart();
						multipart.addBodyPart(messageBodyPart);
						
						MimeBodyPart mbp2 = new MimeBodyPart();
						FileDataSource fds = new FileDataSource("/data/S_BL_DOC/" + bf_inv_file_system_nm); //파일 읽어오기
						mbp2.setDataHandler(new DataHandler(fds)); //파일 첨부
						mbp2.setFileName(MimeUtility.encodeText("기존인보이스.pdf", "euc-kr", "B"));
						// mbp2.setFileName("기존인보이스.pdf");
						multipart.addBodyPart(mbp2);
						
						MimeBodyPart mbp3 = new MimeBodyPart();
						FileDataSource fds3 = new FileDataSource("/data/S_BL_DOC/" + filename); //파일 읽어오기
						mbp3.setDataHandler(new DataHandler(fds3)); //파일 첨부
						mbp3.setFileName(MimeUtility.encodeText("정정인보이스.pdf", "euc-kr", "B"));
						// mbp3.setFileName("정정인보이스.pdf");
						multipart.addBodyPart(mbp3);
						
						MimeBodyPart mbp4 = new MimeBodyPart();
						FileDataSource fds4 = new FileDataSource("/data/tot_pdf/" + filename2); //파일 읽어오기
						mbp4.setDataHandler(new DataHandler(fds4)); //파일 첨부
						mbp4.setFileName(MimeUtility.encodeText("사유서.pdf", "euc-kr", "B"));
						// mbp4.setFileName("사유서.pdf");
						multipart.addBodyPart(mbp4);
						
						MimeBodyPart mbp5 = new MimeBodyPart();
						FileDataSource fds5 = new FileDataSource("/data/tot_pdf/" + filename3); //파일 읽어오기
						mbp5.setDataHandler(new DataHandler(fds5)); //파일 첨부
						mbp5.setFileName(MimeUtility.encodeText("계약서.pdf", "euc-kr", "B"));
						// mbp5.setFileName("계약서.pdf");
						multipart.addBodyPart(mbp5);

//				 		mimeMessage.setSubject(subject); //제목셋팅 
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
				} else {
					
					sql = ""; 
					sql += " SELECT B.EMAIL, B.EMAIL_CC "; 
					sql += " FROM S_INV_PT_HDR_TOT_HSPF A ";
					sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF B ";
					sql += " ON A.COMP_ID = B.COMP_ID ";
					sql += " AND A.FORW_BP_CD = B.BP_CD ";
					sql += " AND B.BP_TYPE = 'A' ";
					sql += " WHERE A.INV_NO = '" + V_INV_NO + "' "; 
					sql += " AND A.COMP_ID='HSN' ";
					sql += " UNION ALL ";
					sql += " SELECT B.EMAIL, B.EMAIL_CC "; 
					sql += " FROM S_INV_PT_HDR_TOT_HSPF A ";
					sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF B ";
					sql += " ON A.COMP_ID = B.COMP_ID ";
					sql += " AND A.INS_BP_CD = B.BP_CD ";
					sql += " AND B.BP_TYPE = 'B' ";
					sql += " LEFT OUTER JOIN (SELECT SUM(DOC_AMT) DOC_AMT, INV_NO, COMP_ID FROM S_INV_PT_DTL_TOT_HSPF_HISTORY GROUP BY INV_NO, COMP_ID) C ";
					sql += " ON A.BF_INV_NO = C.INV_NO ";
					sql += " AND A.COMP_ID = C.COMP_ID ";
					sql += " LEFT OUTER JOIN (SELECT SUM(DOC_AMT) DOC_AMT, INV_NO, COMP_ID FROM S_INV_PT_DTL_TOT_HSPF WHERE INV_NO = '" + V_INV_NO + "' GROUP BY INV_NO, COMP_ID) D ";
					sql += " ON A.INV_NO = D.INV_NO ";
					sql += " AND A.COMP_ID = D.COMP_ID ";
					sql += " LEFT OUTER JOIN S_INV_PT_HDR_TOT_HSPF_HISTORY E ";
					sql += " ON A.BF_INV_NO = E.INV_NO ";
					sql += " AND A.COMP_ID = E.COMP_ID ";
					sql += " WHERE A.INV_NO = '" + V_INV_NO + "' ";
					sql += " AND A.COMP_ID='HSN' ";
					sql += " AND (C.DOC_AMT <> D.DOC_AMT OR E.CFM_INS = 'N') ";
					sql += " UNION ALL ";
					sql += " SELECT B.EMAIL, B.EMAIL_CC "; 
					sql += " FROM S_INV_PT_HDR_TOT_HSPF A ";
					sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF B ";
					sql += " ON A.COMP_ID = B.COMP_ID ";
					sql += " AND A.GMTS_BP_CD = B.BP_CD ";
					sql += " AND B.BP_TYPE = 'C' ";
					sql += " WHERE A.INV_NO = '" + V_INV_NO + "' "; 
					sql += " AND A.COMP_ID='HSN' ";
				
					rs = stmt.executeQuery(sql);
					
					String V_EMAIL = "";
					String V_EMAIL_CC = "";
				
					while (rs.next()) {
						if(rs.getString("EMAIL") != null) { 
							V_EMAIL += rs.getString("EMAIL") + ",";
						}
						if(rs.getString("EMAIL_CC") != null) { 
							V_EMAIL_CC += rs.getString("EMAIL_CC") + ",";
						}
					}
					
					V_EMAIL_CC += "yjw@hsnetw.com,lsj@hsnetw.com";
					
					if(V_MAIN_SERVER_YN.equals("N")) {
						V_EMAIL = "yjw@hsnetw.com";
						V_EMAIL_CC = "";
					}
					
					String[] V_EMAIL_ARR = V_EMAIL.split(",");
					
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
						
						long time2 = System.currentTimeMillis();
						SimpleDateFormat dayTime = new SimpleDateFormat("yyyy-MM-dd");
						SimpleDateFormat dayTime2 = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
						String today = dayTime.format(new Date(time2));
						String now = dayTime2.format(new Date(time2));
		
						
		
						boolean skip = false;
						String client = "";
		
		
						String subject = "화승네트웍스 IV/PK 수출면장 정정 요청";
						//subject = "테스트 메일입니다. 실제 발주X, 메일 내용 형식만 확인요망" ;
						String body = "";
		
						body += "<SPAN style=\"FONT-SIZE: 14pt\"> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> ) </SPAN>";
						body += "<br><br>";
						body += "<br><SPAN style=\"FONT-SIZE: 14pt\">" + "인보이스 번호 :  "  + V_INVOICE_NO + ", 요청일자 :  " + today + "  인보이스에 대해 내역 수정되어 정정요청 드리오니 확인하시어 서류 재업로드 바랍니다. </SPAN>";
						body += "<br><br><span style='color:red'>본 E-MAIL은 발신전용으로 수신이 불가합니다.</span>";
						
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
						//로컬에서만
						//props.put("mail.smtp.ssl.protocols", "TLSv1.2");
		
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
						
						MimeBodyPart mbp2 = new MimeBodyPart();
						FileDataSource fds = new FileDataSource("/data/S_BL_DOC/" + bf_inv_file_system_nm); //파일 읽어오기
						mbp2.setDataHandler(new DataHandler(fds)); //파일 첨부
						//mbp2.setFileName(MimeUtility.encodeText("기존인보이스.pdf", "euc-kr", "B"));
						mbp2.setFileName("기존인보이스.pdf");
						multipart.addBodyPart(mbp2);
						
						MimeBodyPart mbp3 = new MimeBodyPart();
						FileDataSource fds3 = new FileDataSource("/data/S_BL_DOC/" + filename); //파일 읽어오기
						mbp3.setDataHandler(new DataHandler(fds3)); //파일 첨부
						//mbp3.setFileName(MimeUtility.encodeText("정정인보이스.pdf", "euc-kr", "B"));
						mbp3.setFileName("정정인보이스.pdf");
						multipart.addBodyPart(mbp3);
						
						MimeBodyPart mbp4 = new MimeBodyPart();
						FileDataSource fds4 = new FileDataSource("/data/tot_pdf/" + filename2); //파일 읽어오기
						mbp4.setDataHandler(new DataHandler(fds4)); //파일 첨부
						//mbp4.setFileName(MimeUtility.encodeText("사유서.pdf", "euc-kr", "B"));
						mbp4.setFileName("사유서.pdf");
						multipart.addBodyPart(mbp4);
						
						MimeBodyPart mbp5 = new MimeBodyPart();
						FileDataSource fds5 = new FileDataSource("/data/tot_pdf/" + filename3); //파일 읽어오기
						mbp5.setDataHandler(new DataHandler(fds5)); //파일 첨부
						//mbp5.setFileName(MimeUtility.encodeText("계약서.pdf", "euc-kr", "B"));
						mbp5.setFileName("계약서.pdf");
						multipart.addBodyPart(mbp5);
		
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
				}
			}
		} else if (V_TYPE.equals("CFM_U")) {
			
			long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
			SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
			String time = sdf2.format(new Date(curr));

			String newFileName = V_INVOICE_NO+"_INV_"+time;
			String cvtFileName = V_INVOICE_NO+"_INV_"+time;
			
			BufferedReader b_in = null;
			URL obj = new URL(V_URL + "&reportMode=PDF&clientURIEncoding=euc-kr&reportParams=pdfserversave:true,pdfEditable:true,savename:/data/apache/webapps/ROOT/aireport/tot_pdf/" + cvtFileName); // 호출할 url
			HttpURLConnection con = (HttpURLConnection) obj.openConnection();
			con.setRequestMethod("GET");
			b_in = new BufferedReader(new InputStreamReader(con.getInputStream(), "euc-kr"));

			String filename = newFileName + ".pdf";
			
			Path filePath = Paths.get("/data/tot_pdf/" + filename);
		    Path filePathToMove = Paths.get("/data/S_BL_DOC/" + filename);
		    boolean pathExists = Files.exists(filePath, new LinkOption[] {LinkOption.NOFOLLOW_LINKS});
		    if(pathExists == true) {
		    	Files.move(filePath, filePathToMove);
		    }
		    
		    String fakefile_nm = "IV/PK_" + V_INVOICE_NO + ".pdf";
			
			cs = conn.prepareCall("call USP_S_BL_DOC_FILE_TOT_HSPF(?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);
			cs.setString(2, "CFM");
			cs.setString(3, V_INV_NO);
			cs.setString(4, "");
			cs.setString(5, "INV");
			cs.setString(6, fakefile_nm);
			cs.setString(7, filename);
			cs.setString(8, V_USR_ID);
			cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("파일변경이 완료되었습니다.");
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


