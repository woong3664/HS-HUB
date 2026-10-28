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

		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_INV_NO = request.getParameter("V_INV_NO") == null ? "" : request.getParameter("V_INV_NO");
		String V_INVOICE_NO = request.getParameter("V_INVOICE_NO") == null ? "" : request.getParameter("V_INVOICE_NO");
		String V_MAIN_SERVER_YN = request.getParameter("V_MAIN_SERVER_YN") == null ? "" : request.getParameter("V_MAIN_SERVER_YN");
		String V_BP_NM = request.getParameter("V_BP_NM") == null ? "" : request.getParameter("V_BP_NM");
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
		String V_EMAIL = "";
		String V_EMAIL_CC = "";
		
		//이거 실제로 올릴땐 삭제해야된다~~~~~~~~~~~~~~
		//V_MAIN_SERVER_YN = "N";
		// 이줄~!~!~!~!~!
		
		if(V_TYPE.equals("CFM")) {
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
			
		} else if (V_TYPE.equals("EXP")) {
			String sql = ""; 
			sql += " SELECT B.EMAIL, B.EMAIL_CC "; 
			sql += " FROM S_INV_PT_HDR_TOT_HSPF A ";
			sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF B ";
			sql += " ON A.COMP_ID = B.COMP_ID ";
			sql += " AND A.FORW_BP_CD = B.BP_CD ";
			sql += " AND B.BP_TYPE = 'A' ";
			sql += " WHERE A.INV_NO = '" + V_INV_NO + "' "; 
			sql += " AND A.COMP_ID='HSN' ";

			rs = stmt.executeQuery(sql);

			while (rs.next()) {
				if(rs.getString("EMAIL") != null) { 
					V_EMAIL += rs.getString("EMAIL") + ",";
				}
				if(rs.getString("EMAIL_CC") != null) { 
					V_EMAIL += rs.getString("EMAIL_CC") + ",";
				}
			}
		} else {
			V_EMAIL_CC += "lsj@hsnetw.com,";
			
			String sql = ""; 
			sql += " SELECT B.EMAIL, NVL(C.EMAIL, B.EMAIL_CC) EMAIL_CC "; 
			sql += " FROM S_INV_PT_HDR_TOT_HSPF A ";
			sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF B ";
			sql += " ON A.COMP_ID = B.COMP_ID ";
			sql += " AND A.S_BP_CD = B.BP_CD ";
			sql += " AND B.BP_TYPE = 'D' ";
			sql += " LEFT OUTER JOIN Z_USR_INFO_HSPF C ";
			sql += " ON A.COMP_ID = C.COMP_ID ";
			sql += " AND A.INSRT_USR_ID = C.USR_ID ";
			sql += " WHERE A.INV_NO = '" + V_INV_NO + "' "; 
			sql += " AND A.COMP_ID='HSN' ";

			rs = stmt.executeQuery(sql);

			while (rs.next()) {
				if(rs.getString("EMAIL") != null) { 
					V_EMAIL += rs.getString("EMAIL") + ",";
				}
				if(rs.getString("EMAIL_CC") != null) { 
					V_EMAIL_CC += rs.getString("EMAIL_CC") + ",";
				}
			}
		}
		
		if(V_MAIN_SERVER_YN.equals("N")) {
			V_EMAIL = "yjw@hsnetw.com";
			V_EMAIL_CC = "";
		}
		
		if(!V_EMAIL.equals("")) {
		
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
			
			long time = System.currentTimeMillis();
			SimpleDateFormat dayTime = new SimpleDateFormat("yyyy-MM-dd");
			SimpleDateFormat dayTime2 = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
			String today = dayTime.format(new Date(time));
			String now = dayTime2.format(new Date(time));

			boolean skip = false;
			String client = "";
			String subject = "";
			if(V_TYPE.equals("CFM")) {
				subject = V_BP_NM + " 선적서류공유 확정 완료";
			} else if (V_TYPE.equals("EXP")) {
				subject = "[화승네트웍스] 관세법인 확정";
			} else {
				subject = "HS NETW - Shipping Document";
			}
			
			String body = "";
			if(V_TYPE.equals("CFM")) {
				body += "<SPAN style=\"FONT-SIZE: 14pt\"> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> ) 에 접속하시어 해당 인보이스 BL 등록 진행하여 주십시오.</SPAN>";
				body += "<br><br>";
				body += "<br><SPAN style=\"FONT-SIZE: 14pt\">" + " 인보이스관리번호 :  "  + V_INV_NO + ", 인보이스번호 :  "  + V_INVOICE_NO + "가 포워딩,관세법인,보험사에 의해 확정되었습니다. </SPAN>";
				body += "<br><br><span style='color:red'>본 E-MAIL은 발신전용으로 수신이 불가합니다.</span>";
			} else if (V_TYPE.equals("EXP")) {
				body += "<SPAN style=\"FONT-SIZE: 14pt\"> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> ) 에 접속하시어 해당 인보이스 면장 확인 후 확정하여 주십시오.</SPAN>";
				body += "<br><br>";
				body += "<br><SPAN style=\"FONT-SIZE: 14pt\">" + " 인보이스관리번호 :  "  + V_INV_NO + ", 인보이스번호 :  "  + V_INVOICE_NO + "가 관세법인에 의해 확정되었습니다. </SPAN>";
				body += "<br><br><span style='color:red'>본 E-MAIL은 발신전용으로 수신이 불가합니다.</span>";
			} else {
				if(V_BP_CD.equals("04716")||V_BP_CD.equals("04529")||V_BP_CD.equals("00296")||V_BP_CD.equals("04224")) {
					body += "<SPAN style=\"FONT-SIZE: 14pt\"> Please access the platform and check the invoice documents. </SPAN>";
				} else {
					body += "<SPAN style=\"FONT-SIZE: 14pt\"> Please access the platform and check the invoice documents. ( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> )</SPAN>";
				}
				body += "<br><br>";
				body += "<br><SPAN style=\"FONT-SIZE: 14pt\">" + " Shipping documents of INVOICE NO :  "  + V_INVOICE_NO + " has been uploaded.</SPAN>";
				body += "<br><br><span style='color:red'>This E-MAIL is for outgoing use only and cannot be received.</span>";
			}
			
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


