<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="java.nio.file.Path"%>
<%@page import="javax.activation.DataHandler"%>
<%@page import="javax.activation.FileDataSource"%>
<%@page import="javax.mail.internet.MimeUtility"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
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

<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>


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

		String V_COMP_ID = request.getParameter("V_COMP_ID");
		String V_TYPE = request.getParameter("V_TYPE");
		String V_USR_ID = request.getParameter("V_USR_ID");

// 		System.out.println("V_TYPE: " + V_TYPE);
		
		if (V_TYPE.equals("SEND_I")) {
			//전송할 DD_NO를 DB에서 가져온다.
			String V_MAIL_MGM_NO = request.getParameter("V_MAIL_MGM_NO") == null ? "" : request.getParameter("V_MAIL_MGM_NO");
			String V_URL = "";
			
			
			
			cs = conn.prepareCall("call USP_S_DN_QTY_DIREC_MAIL_SEND_LIST(?,?)");
			cs.setString(1, V_MAIL_MGM_NO);//V_COMP_ID
			cs.registerOutParameter(2, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(2);

			ArrayList<String> BP_CD_LIST = new ArrayList<String>();
			ArrayList<String> BP_NM_LIST = new ArrayList<String>();
			ArrayList<String> MAIL_LIST = new ArrayList<String>();
			ArrayList<ArrayList<String>> DD_NO_LIST = new ArrayList<ArrayList<String>>();
			int DD_INDEX = -1;
			while (rs.next()) {
// 				subObject = new JSONObject();
// 				subObject.put("DD_NO", rs.getString("DD_NO"));
// 				subObject.put("MAIL", rs.getString("MAIL"));
// 				subObject.put("BP_CD", rs.getString("BP_CD"));
				String BP_CD = rs.getString("BP_CD");
				String BP_NM = rs.getString("BP_NM");
				String MAIL = rs.getString("MAIL");
				String DD_NO = rs.getString("DD_NO");
				if(!BP_CD_LIST.contains(BP_CD)){
					BP_CD_LIST.add(new String(BP_CD));
					BP_NM_LIST.add(new String(BP_NM));
					MAIL_LIST.add(new String(MAIL));
					ArrayList<String> DD_SUB_LIST = new ArrayList<String>();
					DD_SUB_LIST.add(new String(DD_NO));
					DD_NO_LIST.add(DD_SUB_LIST);
					DD_INDEX++;
				}
				else{
					ArrayList<String> DD_SUB_LIST = new ArrayList<String>();
					DD_SUB_LIST = DD_NO_LIST.get(DD_INDEX);
					if(!DD_SUB_LIST.contains(DD_NO)){
						DD_SUB_LIST.add(new String(DD_NO));
					}
					DD_NO_LIST.set(DD_INDEX, DD_SUB_LIST);
				}
// 				jsonArray.add(subObject);
			}
			
			
			for(int i = 0 ; i < BP_CD_LIST.size() ; i ++){
				long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
				SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
				SimpleDateFormat sdf3 = new SimpleDateFormat("MM월 dd일 E요일");
// 				SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd");
				String time = sdf2.format(new Date(curr));
				String time2 = sdf3.format(new Date(curr));
	// 			String newFileName = V_PO_CFM_DT+"_"+V_MAST_PO_NO+'_'+time;
	// 			String newFileName = V_PO_CFM_DT+"_"+V_M_BP_NM+"_"+V_MAST_PO_NO;
	
				String BP_NM = BP_NM_LIST.get(i);
				String newFileName = BP_NM+" 거래명세서"+time;
// 				String cvtFileName = BP_NM+" 거래명세서"+time;
				String cvtFileName = URLEncoder.encode(BP_NM+" 거래명세서"+time,"euc-kr");
				BufferedReader b_in = null;
				int DD_NO_LIST_SIZE = DD_NO_LIST.get(i).size();
				String V_DD_NO = DD_NO_LIST.get(i).get(0);
				for(int j = 1 ; j < DD_NO_LIST_SIZE ; j ++){
					V_DD_NO = V_DD_NO + "<>" + DD_NO_LIST.get(i).get(j);
				}
// 				System.out.println( i + "번째 DD_NO : " + V_DD_NO);  
				V_DD_NO = URLEncoder.encode(V_DD_NO); 
// 				cvtFileName = URLEncoder.encode(cvtFileName); 
				V_URL = "http://aireport.hsnetw.com/aireport/on_server/S_DD_QTY_RECEIPT.jsp?V_DD_NO=" + V_DD_NO + "";
				URL obj = new URL(V_URL + "&reportMode=PDF&clientURIEncoding=euc-kr&reportParams=pdfserversave:true,skip_decimal_point:true,savename:/data/apache/webapps/ROOT/aireport/tot_pdf/" + cvtFileName); // 호출할 url
				 
				HttpURLConnection con = (HttpURLConnection) obj.openConnection();
				con.setRequestMethod("GET");
				b_in = new BufferedReader(new InputStreamReader(con.getInputStream(), "euc-kr"));
				String savePath = "/data/tot_pdf/";
				String filename = newFileName + ".pdf";
				
	
				//그룹웨어
				// 			String host = "123.142.124.146";
				// 			int port = 25;
				// 			final String username = "admin";
				// 			final String password = "hsnadmin";
				
				//MS365
				String host = "smtp.office365.com";
				int port = 587;
	// 			final String username = "rpa@hsnetw.com";
	// 			final String password = "ghktmd10$*";
	
				final String username = "rpa@hsnetw.com";
				final String password = "ghktmd10$*";
	
				System.setProperty("mail.mime.splitlongparameters", "false");
				
				Properties props = System.getProperties();
				props.put("mail.smtp.host", host);
				props.put("mail.smtp.port", port);
				props.put("mail.smtp.auth", "true");
				props.put("mail.smtp.ssl.enable", "false");
				props.put("mail.smtp.ssl.trust", host);
	// 			props.put("mail.debug.auth", "true");
				props.put("mail.smtp.starttls.enable", "true"); //MS365
				
				props.put("mail.mime.charset", "EUC-KR");
				
	
				Session session2 = Session.getInstance(props, new javax.mail.Authenticator() {
					String	id	= username;
					String	pw	= password;
	
					protected javax.mail.PasswordAuthentication getPasswordAuthentication()
					{
						return new javax.mail.PasswordAuthentication(id, pw);
					}
				});
	// 			session2.setDebug(true);
				String subject = time2 + " " + BP_NM_LIST.get(i)+" 출하분 거래명세표 송부";
				String body = "";
				// 			String body = "<SPAN style=\"FONT-SIZE: 14pt\">";
				// 			body += V_MAIL_CONTENT;
				// 			body += "</SPAN><DIV>&nbsp;</DIV>";
	
				MimeMessage message = new MimeMessage(session2);
				message.setFrom(new InternetAddress("rpa@hsnetw.com"));
	
				
				InternetAddress[] recipientAddress = new InternetAddress[1];
				recipientAddress[0] = new InternetAddress(MAIL_LIST.get(i));
				message.setRecipients(Message.RecipientType.TO, recipientAddress);
	

				InternetAddress[] ccAddress = new InternetAddress[2];
				ccAddress[0] = new InternetAddress("tkia@hsnetw.com");
				ccAddress[1] = new InternetAddress("youna1235@hsnetw.com");
					
				message.setRecipients(Message.RecipientType.CC, ccAddress);
	
				InternetAddress[] bccMailAddr = { new InternetAddress("rpa@hsnetw.com") };
				message.setRecipients(Message.RecipientType.BCC, bccMailAddr);
	
				//	 		InternetAddress[] address = { new InternetAddress(V_EMAIL) };
				//	 		message.setRecipients(Message.RecipientType.TO, address);
				message.setSubject(subject);
	
				MimeBodyPart mbp1 = new MimeBodyPart();
				mbp1.setText(body);
	
				// [파일 처리 시작] 파일 여러건일 경우 아래 반복으로 개선
				MimeBodyPart mbp2 = new MimeBodyPart();
				//	 		FileDataSource fds = new FileDataSource("\\\\123.142.124.170\\data\\apache\\webapps\\ROOT\\aireport\\tot_pdf\\"+filename); //파일 읽어오기
				FileDataSource fds = new FileDataSource(savePath + filename); //파일 읽어오기
				mbp2.setDataHandler(new DataHandler(fds)); //파일 첨부
	// 			mbp2.setFileName(MimeUtility.encodeText(fds.getName(), "euc-kr","B"));
	
				props.setProperty("mail.mime.encodeparameters", "false");
				props.setProperty("mail.mime.allowutf8", "false");
				
				mbp2.setFileName(fds.getName());
	 			//mbp2.setFileName(MimeUtility.encodeText(fds.getName(), "euc-kr", "B"));
				
				
				File attach_file = new File(savePath + filename);
				String attach_file_name = attach_file.getName();
				Path f_path = Paths.get(attach_file.getCanonicalPath());
				String m_type = Files.probeContentType(f_path);
				mbp2.setHeader("Content-Type", m_type);
				
				mbp2.setHeader("Content-Transfer-Encoding", "base64");
				
	// 			mbp2.setDescription(attach_file_name.split("\\.")[0], "EUC-KR");
				//https://m.blog.naver.com/PostView.naver?isHttpsRedirect=true&blogId=grinbi0921&logNo=220988118445 참고함
				
				// [파일처리 끝]
	
				message.setSubject(MimeUtility.encodeText(subject, "euc-kr", "B"));
				Multipart mp = new MimeMultipart();
				mp.addBodyPart(mbp2);
				mp.addBodyPart(mbp1);
	
				message.setContent(mp);
				Transport.send(message);
				
			}
			
			cs = conn.prepareCall("call USP_S_DN_QTY_DIREC_MAIL_SEND_CFM(?)");
			cs.setString(1, V_MAIL_MGM_NO);//V_COMP_ID
			cs.executeQuery();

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


