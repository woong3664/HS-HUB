<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="java.nio.file.Path"%>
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
<%@ page import="java.net.URLEncoder"%>

<%@ page import="java.nio.file.Path"%>
<%@ page import="java.io.*"%>
<%@ page import="org.apache.commons.fileupload.FileItem"%>

<%@ page import="com.hsnetw.util.AES256Util" %>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_MVMT_DT_FR = request.getParameter("V_MVMT_DT_FR") == null ? "" : request.getParameter("V_MVMT_DT_FR").toUpperCase().substring(0, 10);
		String V_MVMT_DT_TO = request.getParameter("V_MVMT_DT_TO") == null ? "" : request.getParameter("V_MVMT_DT_TO").toUpperCase().substring(0, 10);
		String V_M_BP_CD = request.getParameter("V_M_BP_CD") == null ? "" : request.getParameter("V_M_BP_CD").toUpperCase();
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD").toUpperCase();
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM").toUpperCase();
		String V_PALLET_NO = request.getParameter("V_PALLET_NO") == null ? "" : request.getParameter("V_PALLET_NO").toUpperCase();
		String V_PROHIBIT_YN = request.getParameter("V_PROHIBIT_YN") == null ? "" : request.getParameter("V_PROHIBIT_YN").toUpperCase();
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID").toUpperCase();

		if (V_TYPE.equals("S")) {
			cs = conn.prepareCall("call USP_003_S_DN_PROHIBIT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, V_MVMT_DT_FR);//V_MVMT_DT_FR
			cs.setString(4, V_MVMT_DT_TO);//V_MVMT_DT_TO 
			cs.setString(5, V_M_BP_CD);//V_M_BP_NM 
			cs.setString(6, V_ITEM_CD);//V_ITEM_CD 
			cs.setString(7, V_ITEM_NM);//V_ITEM_NM
			cs.setString(8, V_PALLET_NO);//V_PALLET_NO
			cs.setString(9, V_PROHIBIT_YN);//V_PROHIBIT_YN
			cs.setString(10, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(11, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(11);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("PO_NO", rs.getString("PO_NO"));
				subObject.put("PO_SEQ", rs.getString("PO_SEQ"));
				subObject.put("BP_CD", rs.getString("BP_CD"));
				subObject.put("BP_NM", rs.getString("BP_NM"));
				subObject.put("ITEM_CD", rs.getString("ITEM_CD"));
				subObject.put("ITEM_NM", rs.getString("ITEM_NM"));
				subObject.put("IV_TYPE", rs.getString("IV_TYPE"));
				subObject.put("MVMT_DT", rs.getString("MVMT_DT"));
				subObject.put("PALLET_NO", rs.getString("PALLET_NO"));
				subObject.put("GR_QTY", rs.getString("GR_QTY"));
				subObject.put("DN_QTY", rs.getString("DN_QTY"));
				subObject.put("PROHIBIT_YN", rs.getString("PROHIBIT_YN"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("SYNC")) {

			request.setCharacterEncoding("utf-8");
			String[] findList = { "#", "+", "&", "%", " " };
			String[] replList = { "%23", "%2B", "%26", "%25", "%20" };

			String data = request.getParameter("data");
			data = StringUtils.replaceEach(data, findList, replList);
			String jsonData = URLDecoder.decode(data, "UTF-8");
			
			String V_MAIL_CONTENT = "PALLET번호 / 품목코드 / 품목명 / 입고일 / 수량 / 제한여부<br>"; 

				if (jsonData.lastIndexOf("},{") > 0) { //배열일경우
					JSONArray jsonAr = (JSONArray) JSONValue.parse(jsonData);

					for (int i = 0; i < jsonAr.size(); i++) {
						HashMap hashMap = (HashMap) jsonAr.get(i);
						V_TYPE = hashMap.get("V_TYPE") == null ? "" : hashMap.get("V_TYPE").toString();
						V_MVMT_DT_FR = hashMap.get("MVMT_DT") == null ? "" : hashMap.get("MVMT_DT").toString();
						V_ITEM_CD = hashMap.get("ITEM_CD") == null ? "" : hashMap.get("ITEM_CD").toString();
						V_ITEM_NM = hashMap.get("ITEM_NM") == null ? "" : hashMap.get("ITEM_NM").toString();
						V_PALLET_NO = hashMap.get("PALLET_NO") == null ? "" : hashMap.get("PALLET_NO").toString();
						V_PROHIBIT_YN = hashMap.get("PROHIBIT_YN") == null ? "" : hashMap.get("PROHIBIT_YN").toString();
						String V_GR_QTY = hashMap.get("GR_QTY") == null ? "" : hashMap.get("GR_QTY").toString();

						cs = conn.prepareCall("call USP_003_S_DN_PROHIBIT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
						cs.setString(1, V_COMP_ID);//V_COMP_ID 		
						cs.setString(2, V_TYPE);//V_TYPE
						cs.setString(3, V_MVMT_DT_FR);//V_MVMT_DT_FR
						cs.setString(4, "");//V_MVMT_DT_TO 
						cs.setString(5, "");//V_M_BP_NM 
						cs.setString(6, V_ITEM_CD);//V_ITEM_CD 
						cs.setString(7, "");//V_ITEM_NM
						cs.setString(8, V_PALLET_NO);//V_PALLET_NO
						cs.setString(9, V_PROHIBIT_YN);//V_PROHIBIT_YN
						cs.setString(10, V_USR_ID);//V_USR_ID
						cs.registerOutParameter(11, com.tmax.tibero.TbTypes.CURSOR);
						cs.executeQuery();
						
						V_MAIL_CONTENT = V_MAIL_CONTENT + "<br>" + V_PALLET_NO + " / " + V_ITEM_CD + " / " + V_ITEM_NM + " / " + V_MVMT_DT_FR + " / " + V_GR_QTY + " / <b>" + (V_PROHIBIT_YN.equals("Y") ? "제한" : "해제") + "</b>"; 
					}
				} else {
					JSONObject jsondata = JSONObject.fromObject(jsonData);
					V_TYPE = jsondata.get("V_TYPE") == null ? "" : jsondata.get("V_TYPE").toString();
					V_MVMT_DT_FR = jsondata.get("MVMT_DT") == null ? "" : jsondata.get("MVMT_DT").toString();
					V_ITEM_CD = jsondata.get("ITEM_CD") == null ? "" : jsondata.get("ITEM_CD").toString();
					V_ITEM_NM = jsondata.get("ITEM_NM") == null ? "" : jsondata.get("ITEM_NM").toString();
					V_PALLET_NO = jsondata.get("PALLET_NO") == null ? "" : jsondata.get("PALLET_NO").toString();
					V_PROHIBIT_YN = jsondata.get("PROHIBIT_YN") == null ? "" : jsondata.get("PROHIBIT_YN").toString();
					String V_GR_QTY = jsondata.get("GR_QTY") == null ? "" : jsondata.get("GR_QTY").toString();

					cs = conn.prepareCall("call USP_003_S_DN_PROHIBIT_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID 		
					cs.setString(2, V_TYPE);//V_TYPE
					cs.setString(3, V_MVMT_DT_FR);//V_MVMT_DT_FR
					cs.setString(4, "");//V_MVMT_DT_TO 
					cs.setString(5, "");//V_M_BP_NM 
					cs.setString(6, V_ITEM_CD);//V_ITEM_CD 
					cs.setString(7, "");//V_ITEM_NM
					cs.setString(8, V_PALLET_NO);//V_PALLET_NO
					cs.setString(9, V_PROHIBIT_YN);//V_PROHIBIT_YN
					cs.setString(10, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(11, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
					
					V_MAIL_CONTENT = V_MAIL_CONTENT + "<br>" + V_PALLET_NO + " / " + V_ITEM_CD + " / " + V_ITEM_NM + " / " + V_MVMT_DT_FR + " / " + V_GR_QTY + " / <b>" + (V_PROHIBIT_YN.equals("Y") ? "제한" : "해제") + "</b>"; 
				}
				
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("success");
				pw.flush();
				pw.close();
				
				//MS365
				String host = "smtp.office365.com";
				int port = 587;
				final String username = "rpa@hsnetw.com";
				final String password = "ghktmd10$*";

				Properties props = System.getProperties();
				props.put("mail.smtp.host", host);
				props.put("mail.smtp.port", port);
				props.put("mail.smtp.auth", "true");
				props.put("mail.smtp.ssl.enable", "false");
				props.put("mail.smtp.ssl.trust", host);
				props.put("mail.smtp.starttls.enable", "true"); //MS365
				
				Session session2 = Session.getInstance(props, new javax.mail.Authenticator() {
					String	id = username;
					String	pw = password;

					protected javax.mail.PasswordAuthentication getPasswordAuthentication()
					{
						return new javax.mail.PasswordAuthentication(id, pw);
					}
				});
				
				String subject = "출고제한품목 업데이트 알림";
				String body = V_MAIL_CONTENT + "<br><br>위 출고제한품목 업데이트되었으니 참고하시기 바랍니다.";
				
				MimeMessage message = new MimeMessage(session2);
				message.setFrom(new InternetAddress(username));
				
// 				InternetAddress[] recipientAddress = { 
// 						new InternetAddress("global_scm@hsnetw.com"), 
// 						new InternetAddress("msteams_7c6761@hso2o.com"), 
// 						new InternetAddress("msteams_1b2416@hso2o.com") };
// 				message.setRecipients(Message.RecipientType.TO, recipientAddress);
				
				String V_MAIL_ADDR = "jasonpark@hsnetw.com,kmj@hsnetw.com,jwlee@hsnetw.com,lsh@hsnetw.com,jwchoi@hsnetw.com,lhr4558@hsnetw.com,victorgil@hsnetw.com,jww0228@hsnetw.com,parkjb@hsnetw.com,cmg0616@hsnetw.com,sbm616@hsnetw.com,bjg@hsnetw.com,msk@hsnetw.com,youna1235@hsnetw.com,darkjob@hsnetw.com,mike8736@hsnetw.com,csy@hsnetw.com,jjo@hsnetw.com,blair@hsnetw.com,jin88@hsnetw.com,jko@hsnetw.com";
				String[] recipientList = V_MAIL_ADDR.split(",");
				InternetAddress[] recipientAddress = new InternetAddress[recipientList.length];
				
				int count = 0;
				for (String recipient : recipientList) {
					recipientAddress[count] = new InternetAddress(recipient.trim());
					count++;
				}
				message.setRecipients(Message.RecipientType.TO, recipientAddress);
				
				InternetAddress[] ccAddress = { new InternetAddress("hdh91@hsnetw.com") };
				message.setRecipients(Message.RecipientType.CC, ccAddress);

				message.setSubject(subject);

				BodyPart mbp1 = new MimeBodyPart();
				mbp1.setContent(body, "text/html;charset=UTF-8");

				message.setSubject(MimeUtility.encodeText(subject, "euc-kr", "B"));
				Multipart mp = new MimeMultipart();
				mp.addBodyPart(mbp1);

				message.setContent(mp);
				Transport.send(message);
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


