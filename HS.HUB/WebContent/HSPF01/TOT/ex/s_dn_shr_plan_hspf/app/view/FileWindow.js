Ext.define('S_DN_SHR_PLAN_HSPF.view.FileWindow', {
    extend: 'Ext.window.Window',
    alias: 'widget.filewindow',

    requires: [
        'S_DN_SHR_PLAN_HSPF.view.FileWindowViewModel',
        'Ext.container.Container',
        'Ext.form.Label',
        'Ext.form.field.File',
        'Ext.button.Button',
        'Ext.form.field.Hidden'
    ],

    viewModel: {
        type: 'filewindow'
    },
    //height: 800,
    //width: 1400,
    title: '■ 컨테이너 등록',
    modal: true,
    layout: {
        type: 'vbox',
        align: 'stretch'
    },
    items: [
        {
            xtype: 'hiddenfield',
            id: 'hidden_Cont_No',
        },
        {
            xtype: 'hiddenfield',
            id: 'hidden_Pallet_Count',
        },
        {
            xtype: 'hiddenfield',
            id: 'hidden_Select_Count',
        },
    	{
            xtype: 'container',
            layout: {
                type: 'vbox',
                align: 'stretch'
            },
            padding : '10 10 10 10',
            scrollable: true,
            items: [
                {
                    xtype: 'container',
                    scrollable: true,
                    layout: {
                        type: 'hbox',
                        align: 'stretch',
                    },
                    flex : 1,
                    margin : '10 0 0 0',
                    items: [
                    	{
                            xtype: 'textfield',
                            fieldLabel: '요청번호',
                            id: 'W_REQ_NO2',
                            hidden: true,
                        },
                        {
                            xtype: 'textfield',
                            fieldLabel: '상태',
                            id : 'W_STAT_CD2',
                            hidden: true,
                        },
                        {
                            xtype: 'textfield',
                            fieldLabel: '출고지시번호',
                            id : 'W_DD_NO',
                            labelWidth: 80,
                            width: 250,
                            readOnly: true,
                            editable: false,
                            fieldStyle: 'background-color: #ffefbb',
                        },
                        {
                            xtype: 'textfield',
                            fieldLabel: '요청자',
                            id : 'W_REQ_USR_NM2',
                            margin: '0 0 0 10',
                            labelWidth: 60,
                            width: 200,
                            readOnly: true,
                            editable: false,
                            fieldStyle : 'background-color : #E6E9ED',
                        },
                        {
                            xtype: 'textfield',
                            fieldLabel: '품목',
                            id : 'W_ITEM_TYPE_CD2',
                            margin: '0 0 0 10',
                            labelWidth: 40,
                			width: 140,
                            readOnly: true,
                            editable: false,
                            fieldStyle : 'background-color : #E6E9ED',
                        },
                        {
                            xtype: 'textfield',
                            fieldLabel: '고객사',
                            id : 'W_S_BP_NM2',
                            margin: '0 0 0 10',
                            labelWidth: 50,
                            width: 220,
                            readOnly: true,
                            editable: false,
                            fieldStyle : 'background-color : #E6E9ED',
                        },
                        {
                            xtype: 'textfield',
                            fieldLabel: '포워딩',
                            id : 'W_FORW_BP_CD2',
                            margin: '0 0 0 10',
                            labelWidth: 50,
                            width: 180,
                            readOnly: true,
                            editable: false,
                            fieldStyle : 'background-color : #E6E9ED',
                        },
                        {
                            xtype: 'textfield',
                            fieldLabel: '컨테이너타입',
                            id : 'W_CONT_TYPE2',
                            margin: '0 0 0 10',
                            labelWidth: 80,
                            width: 200,
                            readOnly: true,
                            editable: false,
                            fieldStyle : 'background-color : #E6E9ED',
                        },
                        {
                            xtype: 'textfield',
                            fieldLabel: '요청작업일',
                            id : 'W_REQ_DT2',
                            margin: '0 0 0 10',
                            labelWidth: 70,
                            width: 170,
                            readOnly: true,
                            editable: false,
                            fieldStyle : 'background-color : #E6E9ED',
                        },
                        {
                            xtype: 'textfield',
                            fieldLabel: '작업시간',
                            id : 'W_WK_TIME2',
                            margin: '0 0 0 10',
                            labelWidth: 60,
                            width: 120,
                            readOnly: true,
                            editable: false,
                            fieldStyle : 'background-color : #E6E9ED',
                        },
                    ]
                },
                {
                    xtype: 'container',
                    layout: {
                        type: 'hbox',
                        align: 'stretch',
                    },
                    scrollable: true,
                    flex : 1,
                    margin : '10 0 0 0',
                    items: [
                    	{
                            xtype: 'fieldcontainer',
                            id: 'W_ENTER_TIME2',
                            labelWidth: 80,
                            width: 250,
                            fieldLabel: '입차시간 ',
                            layout: {
                                type: 'hbox',
                                align: 'stretch',
                                pack: 'center'
                            },
                            items : [
                            	{
                        			xtype : 'combobox',
                        			flex : 1,
                        			displayField : 'DTL_CD',
                        			autoLoadOnValue : true,
                        			valueField : 'DTL_CD',
                        			editable : false,
                        			id: 'W_ENTER_HH2',
                        			store : Ext.create('Ext.data.Store',
                                    		{
                                    			id:'enter_hh_store2',
                                    			fields : [ 'DTL_CD' ],
                                    			data : [['08'],['09'],['10'],['11'],['12']
                                    			,['13'],['14'],['15'],['16'],['17']]
                                		}),
                        			listeners   : {
                                    },
                        		},
                        		{
                        			xtype : 'label',
                        			margin : '7 10 0 10',
                        			html : '<span style=\'font-weight: bold; font-size: 13px;text-align:center;\'> : </span>',
                        		},
                        		{
                        			xtype : 'combobox',
                        			flex : 1,
                        			displayField : 'DTL_CD',
                        			autoLoadOnValue : true,
                        			valueField : 'DTL_CD',
                        			editable : false,
                        			id: 'W_ENTER_MM2',
                        			store : Ext.create('Ext.data.Store',
                                    		{
                                    			id:'enter_mm_store2',
                                    			fields : [ 'DTL_CD' ],
                                    			data : [['00'],['10'],['20'],['30'],['40'],['50']]
                                		}),
                        			listeners   : {
                                    },
                        		},
                            ]
                        },
                    	{
                            xtype: 'textfield',
                            id : 'W_CAR2',
                            labelWidth: 60,
                            width: 160,
                            margin: '0 0 0 10',
                            fieldLabel: '차량정보'
                        },
                        {
                            xtype: 'textfield',
                            id : 'W_CAR_USR2',
                            labelWidth: 60,
                            width: 200,
                            margin: '0 0 0 10',
                            fieldLabel: '기사정보'
                        },
                        /*{
                			xtype : 'combobox',
                			fieldLabel: '컨테이너타입',
                			labelWidth: 80,
                			width: 180,
                			displayField : 'DTL_NM',
                			autoLoadOnValue : true,
                			valueField : 'DTL_CD',
                			editable : false,
                			margin: '0 0 0 10',
                			id: 'W_CONT_TYPE2',
                			store : Ext.create('Ext.data.Store',
                            		{
                            			id:'cont_type_store2',
                            			fields : [ 'DTL_CD', 'DTL_NM' ],
                            			data : [[ '20FT', '20FT' ],[ '40FT','40FT' ],[ 'LCL','LCL' ]]
                        		}),
                			listeners   : {
                            },
                		},*/
                        {
                            xtype: 'textfield',
                            id : 'W_CONT_NO2',
                            labelWidth: 80,
                            width: 250,
                            margin: '0 0 0 10',
                            fieldLabel: '컨테이너번호'
                        },
                        {
                            xtype: 'textfield',
                            id : 'W_SEAL_NO2',
                            margin: '0 0 0 10',
                            labelWidth: 50,
                            width: 200,
                            fieldLabel: '씰넘버'
                        },
                        {
                        	xtype: 'container',
                        	flex: 1,
                        },
                        {
                            xtype: 'button',
                            id : 'winBackBtn',
                            disabled : true,
                            text: '이전'
                        },
                        {
                            xtype: 'button',
                            id : 'winPackMailBtn',
                            disabled : true,
                            text: '패킹전송'
                        },
                        {
                            xtype: 'button',
                            id : 'winPackingBtn',
                            text: '패킹등록'
                        },
                        {
                            xtype: 'button',
                            id : 'winpoPrintBtn',
                            text: '대성창고발주서출력'
                        },
                        {
                            xtype: 'button',
                            id : 'winpoSendBtn',
                            text: '대성창고발주서전송'
                        },
                        {
                            xtype: 'button',
                            id : 'winPrintBtn',
                            text: '출고지시서출력'
                        },
                        {
                            xtype: 'button',
                            id : 'W_saveBtn',
                            text: '저장',
                            margin: '0 0 0 10',
                        }
                    ]
                }
            ]
        },
        {
            xtype: 'splitter',
            style: 'background-color: gray;'
        },
        {
        	xtype: 'container',
        	flex: 1,
        	id: 'fileform1',
        	layout: {
    	        type: 'hbox',
    	        align: 'stretch'
    	    },
    	    items:[
    	    	{
    	    		xtype: 'container',
    	    		flex: 1,
    	    		layout: {
    	    	        type: 'vbox',
    	    	        align: 'stretch'
    	    	    },
    	    	    padding : '10 0 10 0',
    	    		items:[
    	    			{
    	    				xtype:'label',
    	    				text: '<체크리스트>',
    	    				style: 'text-align: center; font-size: 15px;',
    	    			},
    	    			{
    	    	            xtype: 'form',
    	    	            width: 400,
    	    	            bodyPadding: 10,
    	    	            items: [{
    	    	            	xtype: 'filefield',
    	    	                name: 'file',
    	    	                id: 'fileName',
    	    	                fieldLabel: 'File',
    	    	                labelWidth: 50,
    	    	                msgTarget: 'side',
    	    	                allowBlank: false,
    	    	                anchor: '100%',
    	    	                buttonText: '파일첨부...',
    	    	                listeners:{
    	    	                    afterrender:function(object){
    	    	                        //input type="file" 태그 속성중  multiple이라는 속성 추가
    	    	                        object.fileInputEl.set({multiple:'multiple'});
    	    	                    },
    	    	                    change : function(object, value, eOpts ){
    	    	                    	var form = this.up('form').getForm();
    	    	                    	 if(form.isValid()){
    	    	                    		 var V_DD_NO = Ext.getCmp('W_DD_NO').getValue();
    	    	                    		 var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
    	    	                    		 var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
    	    	                    		 var params = 'V_TYPE=I&V_FILE_TYPE=L&V_DD_NO='+V_DD_NO+'&V_COMP_ID='+V_COMP_ID+'&V_USR_ID='+V_USR_ID;
    	    	                             form.submit({
    	    	                                 url: 'sql/cont_file.jsp?'+params,
    	    	                                 waitMsg: 'Uploading your file...',
    	    	                                 
    	    	                                 success : function(fp, res) { 
    	    	                                	 if(res.result.success){
    	    	                                		 var fileStore = Ext.getStore('FileStore1');
        	    	                                	 fileStore.removeAll();
        	    	                                	 fileStore.load({
        	    											params : {
        	    												V_TYPE : 'S',
        	    												V_FILE_TYPE: 'L',
        	    												V_COMP_ID : V_COMP_ID,
        	    												V_DD_NO : V_DD_NO,
        	    												V_USR_ID : V_USR_ID,
        	    											},
        	    										});
    	    	                                	 }
    	    	                                	 else{
    	    	                                		 Ext.Msg.alert('업로드실패', res.result.resultList);
    	    	                                	 }
    	    	                            		 object.fileInputEl.set({ multiple:'multiple' }); 
    	    	                            		 
    	    	                            	 },
    	    	                            	 failure: function(fp, o) { 
    	    	                            		 if(o.result.success){
    	    	                                		 var fileStore = Ext.getStore('FileStore1');
        	    	                                	 fileStore.removeAll();
        	    	                                	 fileStore.load({
        	    											params : {
        	    												V_TYPE : 'S',
        	    												V_FILE_TYPE: 'L',
        	    												V_COMP_ID : V_COMP_ID,
        	    												V_DD_NO : V_DD_NO,
        	    												V_USR_ID : V_USR_ID,
        	    											},
        	    										});
    	    	                                	 }
    	    	                                	 else{
    	    	                                		 Ext.Msg.alert('업로드실패', o.result.resultList);
    	    	                                	 }
    	    	                            		 object.fileInputEl.set({ multiple:'multiple' }); 
    	    	                            		 
    	    	                            	 }

    	    	                             });
    	    	                         }
    	    	                    }
    	    	                }
    	    	        	}, 
    	    	        	],
    	    	            
    	    	        },
    	    	        {
    	    	        	flex: 1,
    	    	            xtype: 'gridpanel',
    	    	            title: 'My Grid Panel',
    	    	            id: 'fileGrid',
    	    	            style: 'border: 1px solid lightgray; padding: 5px;',
    	    	            tbar : [
    	    						{
    	    		                    id: 'fileDelBtn',
    	    		                    text: '',
    	    		                    margin: '0 3 0 -3',
    	    		                    glyph: 'xf056@FontAwesome',
    	    		                    iconCls: 'grid-del-btn',
    	    		                },
    	    	                    {
    	    	                        xtype: 'label',
    	    	                        flex: 1,
    	    	                        dock: 'bottom',
    	    	                        margin: '3 0 0 15',
    	    	                        text: '※ 파일명을 더블클릭 하시면 다운로드가 시작됩니다.'
    	    	                    }
    	    						],
    	    	            
    	    	            store: 'FileStore1',
    	    	            bodyBorder: false,
    	    	            header: false,
    	    	            columnLines: true, 
    	    	            columns: [
    	    		              {
    	    		            	  xtype: 'rownumberer',
    	    		              },
    	    		              {
    	    		            	  xtype: 'gridcolumn',
    	    		            	  dataIndex: 'V_TYPE',
    	    		            	  style: 'font-size: 12px; text-align: center; font-weight: bold;',
    	    		            	  hidden: true
    	    		            	  
    	    		              },
    	    		              {
    	    		            	  xtype: 'gridcolumn',
    	    		            	  dataIndex: 'DD_NO',
    	    		            	  style: 'font-size: 12px; text-align: center; font-weight: bold;',
    	    		            	  hidden: true
    	    		              },
    	    		              {
    	    		            	  xtype: 'gridcolumn',
    	    		            	  dataIndex: 'FILE_TYPE',
    	    		            	  style: 'font-size: 12px; text-align: center; font-weight: bold;',
    	    		            	  hidden: true
    	    		              },
    	    	                {
    	    	                    xtype: 'gridcolumn',
    	    	                    dataIndex: 'FILE_NM',
    	    	                    style: 'font-size: 12px; text-align: center; font-weight: bold;',
    	    	                    text: '파일명',
    	    	                    flex: 1
    	    	                },
    	    	                {
    	    	                    xtype: 'gridcolumn',
//    	    	                    format: 'Y-m-d H:m:s',
    	    	                    dataIndex: 'INSRT_DT',
    	    	                    style: 'font-size: 12px; text-align: center; font-weight: bold;',
    	    	                    text: '업로드일시',
    	    	                    width: 160,
    	    	                },
    	    	                {
    	    	                    xtype: 'gridcolumn',
    	    	                    dataIndex: 'FILE_SYS_NM',
    	    	                    style: 'font-size: 12px; text-align: center; font-weight: bold;',
    	    	                    text: '파일명(hidden)',
    	    	            	  hidden: true
    	    	                },
    	    	            ],
    	    	            selModel: {
    	    	                selType: 'checkboxmodel',
    	    	                listeners: {
    	    	                	select: function(rowmodel, record, index, eOpts) {
    	    	                    	record.set('V_TYPE', 'D');
    	    	                    },
    	    	                    deselect: function(rowmodel, record, index, eOpts) {
    	    	                    	record.set('V_TYPE', '');
    	    	                    }
    	    	                },
    	    	                mode: 'MULTI'
    	    	            },
    	    	        }
    	    		]
    	    	},
    	    	{
    	            xtype: 'splitter',
    	            style: 'background-color: gray;'
    	        },
    	    	{
    	    		xtype: 'container',
    	    		flex: 1,
    	    		id: 'fileform2',
    	    		layout: {
    	    	        type: 'vbox',
    	    	        align: 'stretch'
    	    	    },
    	    	    padding : '10 0 10 0',
    	    		items:[
    	    			{
    	    				xtype:'label',
    	    				text: '<컨테이너작업사진>',
    	    				style: 'text-align: center; font-size: 15px;',
    	    			},
    	    			{
    	    	            xtype: 'form',
    	    	            width: 400,
    	    	            bodyPadding: 10,
    	    	            items: [{
    	    	            	xtype: 'filefield',
    	    	                name: 'file',
    	    	                id: 'fileName2',
    	    	                fieldLabel: 'File',
    	    	                labelWidth: 50,
    	    	                msgTarget: 'side',
    	    	                allowBlank: false,
    	    	                anchor: '100%',
    	    	                buttonText: '파일첨부...',
    	    	                listeners:{
    	    	                    afterrender:function(object){
    	    	                        //input type="file" 태그 속성중  multiple이라는 속성 추가
    	    	                        object.fileInputEl.set({multiple:'multiple'});
    	    	                    },
    	    	                    change : function(object, value, eOpts ){
    	    	                    	var form = this.up('form').getForm();
    	    	                    	 if(form.isValid()){
    	    	                    		 var V_DD_NO = Ext.getCmp('W_DD_NO').getValue();
    	    	                    		 var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
    	    	                    		 var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
    	    	                    		 var params = 'V_TYPE=I&V_FILE_TYPE=R&V_DD_NO='+V_DD_NO+'&V_COMP_ID='+V_COMP_ID+'&V_USR_ID='+V_USR_ID;
    	    	                             form.submit({
    	    	                                 url: 'sql/cont_file.jsp?'+params,
    	    	                                 waitMsg: 'Uploading your file...',
    	    	                                 
    	    	                                 success : function(fp, res) { 
    	    	                                	 if(res.result.success){
    	    	                                		 var fileStore = Ext.getStore('FileStore2');
        	    	                                	 fileStore.removeAll();
        	    	                                	 fileStore.load({
        	    											params : {
        	    												V_TYPE : 'S',
        	    												V_FILE_TYPE: 'R',
        	    												V_COMP_ID : V_COMP_ID,
        	    												V_DD_NO : V_DD_NO,
        	    												V_USR_ID : V_USR_ID,
        	    											},
        	    										});
    	    	                                	 }
    	    	                                	 else{
    	    	                                		 Ext.Msg.alert('업로드실패', res.result.resultList);
    	    	                                	 }
    	    	                            		 object.fileInputEl.set({ multiple:'multiple' }); 
    	    	                            		 
    	    	                            	 },
    	    	                            	 failure: function(fp, o) { 
    	    	                                	 
    	    	                                	 if(o.result.success){
    	    	                                		 var fileStore = Ext.getStore('FileStore2');
        	    	                                	 fileStore.removeAll();
        	    	                                	 fileStore.load({
        	    											params : {
        	    												V_TYPE : 'S',
        	    												V_FILE_TYPE: 'R',
        	    												V_COMP_ID : V_COMP_ID,
        	    												V_DD_NO : V_DD_NO,
        	    												V_USR_ID : V_USR_ID,
        	    											},
        	    										});
    	    	                                	 }
    	    	                                	 else{
    	    	                                		 Ext.Msg.alert('업로드실패', o.result.resultList);
    	    	                                	 }
    	    	                            		 object.fileInputEl.set({ multiple:'multiple' }); 
    	    	                            		 
    	    	                            	 }

    	    	                             });
    	    	                         }
    	    	                    }
    	    	                }
    	    	        	}, 
    	    	        	],
    	    	            
    	    	        },
    	    	        {
    	    	        	flex: 1,
    	    	            xtype: 'gridpanel',
    	    	            title: 'My Grid Panel',
    	    	            id: 'fileGrid2',
    	    	            style: 'border: 1px solid lightgray; padding: 5px;',
    	    	            tbar : [
    	    						{
    	    		                    id: 'fileDelBtn2',
    	    		                    text: '',
    	    		                    margin: '0 3 0 -3',
    	    		                    glyph: 'xf056@FontAwesome',
    	    		                    iconCls: 'grid-del-btn',
    	    		                },
    	    	                    {
    	    	                        xtype: 'label',
    	    	                        flex: 1,
    	    	                        dock: 'bottom',
    	    	                        margin: '3 0 0 15',
    	    	                        text: '※ 파일명을 더블클릭 하시면 다운로드가 시작됩니다.'
    	    	                    },
    	    	                    {
    	    		                    id: 'fileBatchDownBtn',
    	    		                    text: '일괄다운로드',
    	    		                    
    	    		                },
    	    	                    
    	    						],
    	    	            
    	    	            store: 'FileStore2',
    	    	            bodyBorder: false,
    	    	            header: false,
    	    	            columnLines: true, 
    	    	            columns: [
    	    		              {
    	    		            	  xtype: 'rownumberer',
    	    		              },
    	    		              {
    	    		            	  xtype: 'gridcolumn',
    	    		            	  dataIndex: 'V_TYPE',
    	    		            	  style: 'font-size: 12px; text-align: center; font-weight: bold;',
    	    		            	  hidden: true
    	    		            	  
    	    		              },
    	    		              {
    	    		            	  xtype: 'gridcolumn',
    	    		            	  dataIndex: 'DD_NO',
    	    		            	  style: 'font-size: 12px; text-align: center; font-weight: bold;',
    	    		            	  hidden: true
    	    		              },
    	    		              {
    	    		            	  xtype: 'gridcolumn',
    	    		            	  dataIndex: 'FILE_TYPE',
    	    		            	  style: 'font-size: 12px; text-align: center; font-weight: bold;',
    	    		            	  hidden: true
    	    		              },
    	    	                {
    	    	                    xtype: 'gridcolumn',
    	    	                    dataIndex: 'FILE_NM',
    	    	                    style: 'font-size: 12px; text-align: center; font-weight: bold;',
    	    	                    text: '파일명',
    	    	                    flex: 1
    	    	                },
    	    	                {
    	    	                    xtype: 'gridcolumn',
//    	    	                    format: 'Y-m-d H:m:s',
    	    	                    dataIndex: 'INSRT_DT',
    	    	                    style: 'font-size: 12px; text-align: center; font-weight: bold;',
    	    	                    text: '업로드일시',
    	    	                    width: 160,
    	    	                },
    	    	                {
    	    	        			xtype : 'actioncolumn',
    	    	        			style : 'font-size: 12px; text-align: center; font-weight: bold;',
    	    	        			dataIndex : 'IMAGE',
    	    	        			id : 'R_IMAGE',
    	    	        			text : '이미지',
    	    	        			width : 300,
    	    	        			renderer : function(value, metaData, record, rowIndex, colIndex, store, view) {
    	    	        				if (!!!value) {
    	    	        					//					return '<img src=\'../../../images/NOIMAGES.png\' height=100 width=100>';
    	    	        				} else {
    	    	        					return '<img src=\'' + value + '\' height=280 width=280>';
    	    	        				}
    	    	        			},
    	    	        		},
    	    	                {
    	    	                    xtype: 'gridcolumn',
    	    	                    dataIndex: 'FILE_SYS_NM',
    	    	                    style: 'font-size: 12px; text-align: center; font-weight: bold;',
    	    	                    text: '파일명(hidden)',
    	    	            	  hidden: true
    	    	                },
    	    	            ],
    	    	            selModel: {
    	    	                selType: 'checkboxmodel',
    	    	                listeners: {
    	    	                	select: function(rowmodel, record, index, eOpts) {
    	    	                    	record.set('V_TYPE', 'D');
    	    	                    },
    	    	                    deselect: function(rowmodel, record, index, eOpts) {
    	    	                    	record.set('V_TYPE', '');
    	    	                    }
    	    	                },
    	    	                mode: 'MULTI'
    	    	            },
    	    	        }
    	    		]
    	    	},
    	    ]
        },
    	

        {
        	xtype: 'container',
        	flex: 1,
        	id: 'fileform3',
        	hidden : true,
        	layout: {
    	        type: 'hbox',
    	        align: 'stretch'
    	    },
    	    items:[
    	    	{
    	    		xtype: 'container',
    	    		flex: 1,
    	    		layout: {
    	    	        type: 'vbox',
    	    	        align: 'stretch'
    	    	    },
    	    	    padding : '10 0 10 0',
    	    		items:[
    	    			{
    	    				xtype:'label',
    	    				text: '<작업 예정 리스트>',
    	    				style: 'text-align: center; font-size: 15px;',
    	    			},
    	    			{
    	    	    		xtype: 'container',
    	    	    		height : 15,
    	    	    		maxHeight : 15,
    	    	    		minHeight : 15,
    	    	    		flex : 1,
    	    			},
    	    			{
    	    				xtype : 'gridpanel',
    	    				flex : 1,
    	    				style : 'border: 1px solid lightgray; padding: 5px;',
    	    				header : false,
    	    				title : 'My Grid Panel',
    	    				store : 'MyStore',
    	    				id : 'myGrid',
    	    				columns : [ {
    	    					xtype : 'rownumberer',
    	    					width : 40
    	    				},
    	    				{
    	    					xtype : 'gridcolumn',
    	    					style : 'font-size: 12px; text-align: center; font-weight: bold;',
    	    					width : 150,
    	    					dataIndex : 'V_TYPE',
    	    					text : 'V_TYPE',
    	    					hidden : true,
    	    				},
    	    				{
    	    					xtype : 'gridcolumn',
    	    					style : 'font-size: 12px; text-align: center; font-weight: bold;',
    	    					width : 150,
    	    					dataIndex : 'DD_SEQ',
    	    					text : 'DD_SEQ',
    	    					hidden : true,
    	    				},    	    				
    	    				{
    	    					xtype : 'gridcolumn',
    	    					style : 'font-size: 12px; text-align: center; font-weight: bold;',
    	    					width : 120,
    	    					dataIndex : 'ITEM_CD',
    	    					text : '품목코드',
    	    					//hidden : true,
    	    				}, 
    	    			    {
    	    					xtype : 'gridcolumn',
    	    					style : 'font-size: 12px; text-align: center; font-weight: bold;',
    	    					width : 250,
    	    					dataIndex : 'ITEM_NM',
    	    					text : '품목명',
    	    					//hidden: true,
    	    				},
    	    				{
    	    					xtype : 'numbercolumn',
    	    					style : 'font-size: 12px; text-align: center; font-weight: bold;',
    	    					width : 100,
    	    					dataIndex : 'DD_QTY',
    	    					align : 'right',
    	    					text : '요청수량',
    	    					format : '0,000',
    	    					editor : {
    	    						xtype : 'numberfield',
    	    		                decimalPrecision: 0,
    	    		                allowDecimals: true,						
    	    						format : '0,000',
    	    						align : 'right'
    	    					},
    	    				},
    	    				{
    	    					xtype : 'gridcolumn',
    	    					style : 'font-size: 12px; text-align: center; font-weight: bold;',
    	    					width : 120,
    	    					dataIndex : 'DIFF_QTY',
    	    					align : 'right',
    	    					text : 'PALLET 수량',
    	    				},
    	    			],
    	    				viewConfig : {
    	    					enableTextSelection : true,
    	    					columnLines: true,
    	    					getRowClass : function(record, index) {
    	    						var diff_qty = record.get('DIFF_QTY');
    	    						if (diff_qty === '0') {
    	    							return 'bg-green';
    	    						}
    	    					},
    	    				},
    	    				    	    				
    	    				selModel : {
    	    					selType : 'checkboxmodel',
    	    					mode : 'MULTI',
    	    					checkOnly : true,
    	    					allowDeselect : true,
    	    					listeners : {
    	    						beforeselect : function (rowmodel, record, index, eOpts) {
        	    						var diff_qty = record.get('DIFF_QTY');
        	    						if (diff_qty === '0') {
        	    							return false;
        	    						}
    	    						},
    	    					}
    	    				},
    	    				plugins : [ {
    	    					ptype : 'gridexporter'
    	    				}, {
    	    	        		ptype : 'clipboard',
    	    	        	} ],
    	    				features : [ {
    	    					ftype : 'summary',
    	    					dock : 'bottom'
    	    				} ],
    	    				listeners:
    	    			    {
    	    			    	cellkeydown: function(cell, td, cellIndex, record, tr, rowIndex, e, eOpts ) {
    	    			    		var pastedColumn = cell.getColumnManager().columns[cellIndex].dataIndex;
    	    			            if (e.ctrlKey && e.getKey() == e.V){
    	    			            	var task = new Ext.util.DelayedTask(function(){
    	    			            		var tbButtonController = S_EX_FNS_TOT_HSPF.app.getController("TbButtonController");
    	    			            		tbButtonController.syncItem2();
    	    			            	});

    	    			            	task.delay(1000);
    	    			            }
    	    			        }
    	    			    },
    	    			}                        
    	    		]
    	    	},
    	 {   	
	    		xtype: 'container',
	    		width : 80,
	    		margin : '0,20,0,20',
	    		layout: {
	    	        type: 'hbox',
	    	        align: 'stretch'
	    	    },
	    	    items:[
                    {
                        xtype: 'container',
                        width : 16
                    },
                    {
                        xtype: 'container',
                        flex : 1,
                        width : 60,
        	    		layout: {
        	    	        type: 'vbox',
        	    	        align: 'stretch'
        	    	    },
        	    	    items:[
        	    	    	
        	    	    	 {
        	                        xtype: 'container',
        	                        flex : 1,
        	                        height : 500,
        	                        maxHeight : 500,
        	                    },
        	                    {
        	                        xtype: 'button',
        	                        id : 'Cont_Add',
        	                        style : 'font-size: 20px; text-align: center; font-weight: bold;!important;',
        	                        height : 100,
        	                        maxHeight : 100,        	                        
        	                        text: '▷'
        	                    },
        	                    {
        	                        xtype: 'container',
        	                        flex : 1,
        	                    },
        	                    {
        	                        xtype: 'button',
        	                        id : 'Cont_Del',
        	    					style : 'font-size: 20px; text-align: center; font-weight: bold;!important;',
        	                        height : 100,
        	                        maxHeight : 100,
        	                        text: '◁'
        	                    },
        	                    {
        	                        xtype: 'container',
        	                        flex : 1,
        	                        height : 500,
        	                        maxHeight : 500,
        	                    },
        	    	    	]
                    },
                    /*
                    {
                        xtype: 'container',
                        width : 10
                    },
                    */
	    	    	]
        },
    	    	/*
    	    	{
    	            xtype: 'splitter',
    	            style: 'background-color: gray;'
    	        },
    	        */
        
    	{
    		xtype: 'container',
    		//flex: 1,
            //style: 'border:1px solid #000000; background-color: #FFFFFF !important;',
    		layout: {
    	        type: 'vbox',
    	        align: 'stretch'
    	    },
    	    padding : '10 10 10 10',
    		items:[
    			{
    				xtype:'label',
    				text: '<실 선적 리스트>',
    				style: 'text-align: center; font-size: 15px;',
    			},
    			{
    	    		xtype: 'container',
    	    		height : 15,
    	    		maxHeight : 15,
    	    		minHeight : 15,
    	    		flex : 1,
    			},
    			
    	    	{
    	    		xtype: 'container',
    	    		//flex: 1,
                    width: 880,
                    //height : 595,
                    height : 645,
                    //style: 'border:1px solid #000000; background-color: #FFFFFF !important;',
    	    		layout: {
    	    	        type: 'hbox',
    	    	        align: 'stretch'
    	    	    },
    	    		items:[    			
    	    			{
    	    	    		xtype: 'container',
    	    	    		width : 16,
    	    			},
    	    	{
    	    		xtype: 'container',
    	    		//flex: 1,
    	    		id: 'fileform4',
                    width: 420,
                    height : 640,
                    style: 'border:1px solid #000000; background-color: #FFFFFF !important;',
    	    		layout: {
    	    	        type: 'vbox',
    	    	        align: 'stretch'
    	    	    },
    	    		items:[

                        {
                            xtype: 'container',
                            //flex : 1,

                            layout: {
                                type: 'hbox',
                                align: 'stretch'
                            },
                            items: [
                                {
                                    xtype: 'container',
                                    width : 16,
                                },
                                {
                                    xtype: 'container',
                                    layout: {
                                        type: 'vbox',
                                        align: 'stretch'
                                    },
                                    items: [
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-1-1',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF; !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-1-2',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-1-3',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-1-4',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-1-5',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },                                        
                                    ]
                                },
                                {
                                    xtype: 'container',
                                    width: 16
                                },
                                {
                                    xtype: 'container',
                                    layout: {
                                        type: 'vbox',
                                        align: 'stretch'
                                    },
                                    items: [
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-2-1',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-2-2',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-2-3',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-2-4',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-2-5',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                    ]
                                },
                                {
                                    xtype: 'container',
                                    width: 16,
                                }
                            ]
                        },
    	    		],   	    		
    	    	},
    			{
    	    		xtype: 'container',
    	    		width : 16,
    			},     	    	
    	    	{
    	    		xtype: 'container',
    	    		//flex: 1,
    	    		id: 'fileform5',
                    width: 420,
                    height : 645,
                    style: 'border:1px solid #000000; background-color: #FFFFFF !important;',
    	    		layout: {
    	    	        type: 'vbox',
    	    	        align: 'stretch'
    	    	    },
    	    		items:[

                        {
                            xtype: 'container',
                            //flex : 1,

                            layout: {
                                type: 'hbox',
                                align: 'stretch'
                            },
                            items: [
                                {
                                    xtype: 'container',
                                    height: 16,
                                    minHeight: 16,
                                    width: 16,
                                    layout: {
                                        type: 'hbox',
                                        align: 'stretch'
                                    },
                                },
                                {
                                    xtype: 'container',
                                    layout: {
                                        type: 'vbox',
                                        align: 'stretch'
                                    },
                                    items: [
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                            widht : 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-3-1',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-3-2',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-3-3',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-3-4',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-3-5',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                    ]
                                },
                                {
                                    xtype: 'container',
                                    height: 16,
                                    minHeight: 16,
                                    width: 16
                                },
                                {
                                    xtype: 'container',
                                    layout: {
                                        type: 'vbox',
                                        align: 'stretch'
                                    },
                                    items: [
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-4-1',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-4-2',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-4-3',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-4-4',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                        {
                                            xtype: 'container',
                                            height: 110,
                                            id: 'cont-4-5',
                                            padding : '5 5 5 5',
                                            style: 'border:2px solid #000000; background-color: #FFFFFF !important;',
                                            width: 185,
                                        },
                                        {
                                            xtype: 'container',
                                            flex: 1,
                                            height: 16,
                                            maxHeight: 16,
                                        },
                                    ]
                                },
                                {
                                    xtype: 'container',
                                    height: 16,
                                    minHeight: 16,
                                    width: 16,
                                    flex : 1,
                                }
                            ]
                        },
    	    		],   	    		
    	    	},
    			{
    	    		xtype: 'container',
    	    		width : 16,
    			},
    	    	],
    	    	},
    	    ]
    	},
        ],
	    listeners: {
	    	 el: {
	             click: function (event, target) {
	                 //var clickedCmps = Ext.getCmp(target.id);
	                 
	                 var realTarget = event.target;

	                 while (realTarget && !realTarget.id) {
	                     realTarget = realTarget.parentNode;
	                 }

	                 if (!realTarget) {
	                     return;
	                 }
	                 
	                 var realId = realTarget.id.replace(/-innerCt$/, '');
	                 realId = realId.replace(/-targetEl$/, '');
	                 var clickedCmp = Ext.getCmp(realId);    	    	                 
	                 
	                 // id에 'cont'가 포함된 container만 반응
	                 if (clickedCmp && clickedCmp.getId().includes('cont-') && target.contains(event.target)) {

	                     // 모든 cont가 포함된 container 초기화
	                     Ext.ComponentQuery.query('container').forEach(function(cmp) {
	                         if (cmp.getEl() && cmp.getId() && cmp.getId().includes('cont-')) {
	                             cmp.getEl().dom.style.border = '2px solid #000000';
	                         }
	                     });

	                     // 클릭한 cont만 border 두껍게
	                     Ext.getCmp('hidden_Cont_No').setValue(clickedCmp.getId());
	                     clickedCmp.getEl().dom.style.border = '4px solid blue';
	                 }
	             }
	         }
	    }        
        },        
        
    ]

});