<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="javax.activation.DataHandler"%>
<%@page import="javax.activation.FileDataSource"%>
<%@page import="javax.mail.internet.MimeUtility"%>
	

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

<%@ page import="java.nio.file.Path"%>
<%@ page import="java.io.*"%>
<%@ page import="java.util.*"%>
<%@ page import="java.lang.*"%>
<%@page import="org.apache.commons.fileupload.FileItem"%>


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

		String V_AG_CD = request.getParameter("V_AG_CD") == null ? "" : request.getParameter("V_AG_CD");
		String V_AG_NM = request.getParameter("V_AG_NM") == null ? "" : request.getParameter("V_AG_NM");
		String V_PO_NO = request.getParameter("V_PO_NO") == null ? "" : request.getParameter("V_PO_NO");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_MAIN_SERVER_YN = request.getParameter("V_MAIN_SERVER_YN") == null ? "" : request.getParameter("V_MAIN_SERVER_YN");
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
		
		String[] V_PO_ARR = V_PO_NO.split(",");
		String V_EMAIL = "";
		String V_EMAIL_CC = "yjw@hsnetw.com";
		
		String sql = ""; 
		sql += " SELECT EMAIL FROM B_AGENT_HDR_TOT_HSPF "; 
		sql += " WHERE AG_CD = '" + V_AG_CD + "' ";
		sql += " AND COMP_ID = 'HSN' ";
	
		rs = stmt.executeQuery(sql);
	
		while (rs.next()) {
			if(rs.getString("EMAIL") != null) {
				V_EMAIL = rs.getString("EMAIL");
			}
		}
		
		if(V_MAIN_SERVER_YN.equals("N")) {
			V_EMAIL = "yjw@hsnetw.com";
			V_EMAIL_CC = "";
		}
		
		if(V_MAIN_SERVER_YN.equals("Y") && V_BP_CD.equals("00000")) {
			V_EMAIL = "yjw@hsnetw.com";
			V_EMAIL_CC = "sally@hsnetw.com";
		}
		
		String[] V_EMAIL_ARR = V_EMAIL.split(",");
		
		InternetAddress[] toAddr = new InternetAddress[V_EMAIL_ARR.length];
		
		boolean err = false; 
		for(int i = 0 ; i < V_EMAIL_ARR.length ; i ++){
			//올바른 메일 주소 형식인지 체크
			String regex = "^[_a-z0-9-]+(.[_a-z0-9-]+)*@(?:\\w+\\.)+\\w+$"; 
			Pattern p = Pattern.compile(regex); 
			Matcher m = p.matcher(V_EMAIL_ARR[i]); 
			if(m.matches()) { 
				err = true; 
				toAddr[i] = new InternetAddress (V_EMAIL_ARR[i]);
			}
		}
		
		if(err){
			long time = System.currentTimeMillis();
			SimpleDateFormat dayTime = new SimpleDateFormat("yyyy-MM-dd");
			SimpleDateFormat dayTime2 = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
			String today = dayTime.format(new Date(time));
			String now = dayTime2.format(new Date(time));

			boolean skip = false;
			String client = "";

			String subject = "";
			if(V_TYPE.equals("I")) {
				subject = "[화승네트웍스] LC확정";
			} else {
				subject = "[화승네트웍스] LC확정취소";
			}
			//subject = "테스트 메일입니다. 실제 발주X, 메일 내용 형식만 확인요망" ;
			String body = "";
			if(V_TYPE.equals("I")) {
				body += "<SPAN style=\"FONT-SIZE: 14pt\"> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> ) 에 접속하시어 해당 발주의 LC를 확인 해주시기 바랍니다</SPAN>";
			} else {
				body += "<SPAN style=\"FONT-SIZE: 14pt\"> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> ) 하기 발주 LC 확정 취소</SPAN>";
			}
			body += "<br><br>";
			for(int i = 0; i < V_PO_ARR.length; i ++) {
				body += "<br><SPAN style=\"FONT-SIZE: 14pt\">" + (i+1) + ". 발주번호 :  "  + V_PO_ARR[i] + " </SPAN>";
			}
			body += "<br><br><span style='color:red'>본 E-MAIL은 발신전용으로 수신이 불가합니다.</span>";
			
			//아웃룩
			String host = "smtp.office365.com";
			int port = 587;

			final String username = "rpa@hsnetw.com";
			final String password = "ghktmd10$*";

			Properties props = System.getProperties();
			props.put("mail.smtp.host", host);
			props.put("mail.smtp.port", port);
			props.put("mail.smtp.auth", "true");
// 			props.put("mail.smtp.ssl.enable", "false");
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
// 			mimeMessage.setRecipient(Message.RecipientType.TO, new InternetAddress(recipient));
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

//	 		mimeMessage.setSubject(subject); //제목셋팅 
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
		
		
		
		

	} catch (Exception e) {
		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(e.toString());
		pw.flush();
		pw.close();

		e.printStackTrace();
	} finally {
		if (cs != null)
			try {
				cs.close();
			} catch (SQLException ex) {
			}
		if (cs2 != null)
			try {
				cs2.close();
			} catch (SQLException ex) {
			}
		if (cs3 != null)
			try {
				cs3.close();
			} catch (SQLException ex) {
			}
		if (rs != null)
			try {
				rs.close();
			} catch (SQLException ex) {
			}
		if (stmt != null)
			try {
				stmt.close();
			} catch (SQLException ex) {
			}
		if (conn != null)
			try {
				conn.close();
			} catch (SQLException ex) {
			}
	}
%>


