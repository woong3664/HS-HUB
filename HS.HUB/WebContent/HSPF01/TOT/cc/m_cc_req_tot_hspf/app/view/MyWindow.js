Ext.define('M_CC_REQ_TOT_HSPF.view.MyWindow', {
    extend: 'Ext.window.Window',
    alias: 'widget.mywindow',

    requires: [
        'M_CC_REQ_TOT_HSPF.view.MyWindowViewModel',
        'Ext.container.Container',
        'Ext.form.Label',
        'Ext.form.field.File',
        'Ext.button.Button'
    ],

    viewModel: {
        type: 'mywindow'
    },
    height: 500,
    width: 700,
    title: '■ 첨부파일',
    modal: true,
    initComponent: function () {
        var me = this;
        me.callParent(arguments);
        me.mon(Ext.getBody(), 'click', function(el, e){
            me.close(me.closeAction);
        }, me, { delegate: '.x-mask' });
    },
    layout: {
        type: 'vbox',
        align: 'stretch'
    },
    items: [
    	{
    		xtype : 'form',
    		width : 400,
    		bodyPadding : 10,
    		items : [
    	{
			xtype : 'filefield',
			name : 'file',
			id : 'fileName1',
			fieldLabel : '파일',
			labelWidth : 40,
			margin : '0 0 0 30',
			msgTarget : 'side',
			allowBlank : false,
			anchor : '60%',
			buttonText : '파일첨부',
			emptyText : '첨부파일을 여기에 끌어다 놓거나 파일첨부 버튼을 클릭해주세요.',
			listeners : {
				afterrender : function(view) {
					view.fileInputEl.set({
						multiple : 'multiple'
					});
					var body = view.el;
					var form = this.up('form').getForm();

			        if (window.File && window.FileList && window.FileReader) {
			            this.target = new Ext.drag.Target({
			                element: body,
			                listeners: {
			                	scope : this,
			                	drop : {
			    					fn : 'drop',
			    					element : body
			    				},
			    				dragenter : {
			    					fn : 'dragenter',
			    					element : body
			    				},
			    				dragleave : {
			    					fn : 'dragleave',
			    					element : body
			    				},
			                }
			            });
			        } else {
			            Ext.getCmp('fileName1').addCls('nosupport');
			        }
				},
			    
				change : function(object, value, eOpts) {
					
					var form = this.up('form').getForm();
					if (form.isValid()) {
						var gridRecord = Ext.getCmp('myGrid').getSelectionModel().getSelection();
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
						var params = 'V_TYPE=I&V_BL_NO=' + gridRecord[0].get('BL_NO') + '&V_BL_DOC_NO=' + gridRecord[0].get('BL_DOC_NO') + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;

						form.submit({
							url : 'sql/M_CC_REQ_FILE_HSPF.jsp?' + params,
							waitMsg : 'Uploading your file...',

							success : function(fp, res) {
								var fileStore = Ext.getStore('FileStore');
								fileStore.removeAll();
							   	fileStore.load({
										params : {
											V_TYPE : 'S',
											V_COMP_ID: parent.Ext.getCmp('GCOMP_ID').getValue(),
						        			V_USR_ID: parent.Ext.getCmp('GUSER_ID').getValue(),
											V_BL_NO: gridRecord[0].get('BL_NO'),
										},
										callback : function(records, operations, success) {
											Ext.toast({
												title : ' ',
												timeout : 1000,
												html : '파일첨부완료',
												style : 'text-align: center',
												align : 't',
												width : 130,
											});
										}
									});
								object.fileInputEl.set({
									multiple : 'multiple'
								});

							},
							failure : function(fp, o) {
								var fileStore = Ext.getStore('FileStore');
								fileStore.removeAll();
							   	fileStore.load({
										params : {
											V_TYPE : 'S',
											V_COMP_ID: parent.Ext.getCmp('GCOMP_ID').getValue(),
						        			V_USR_ID: parent.Ext.getCmp('GUSER_ID').getValue(),
											V_BL_NO: gridRecord[0].get('BL_NO'),
										},
										callback : function(records, operations, success) {
											Ext.toast({
												title : ' ',
												timeout : 1000,
												html : '파일첨부완료',
												style : 'text-align: center',
												align : 't',
												width : 130,
											});
										}
									});
								object.fileInputEl.set({
									multiple : 'multiple'
								});

							}

						});
					}
				}
			},
			drop : function(target,info) {
				var store = Ext.create('Ext.data.Store', {
					fields : [ 'name', 'size', 'file', 'status' ]
				});

				Ext.Array.forEach(Ext.Array.from(info.files), function(file) {
					store.add({
						file : file,
						name : file.name,
						size : file.size,
						status : 'Ready'

					});
				});
				
				for (var i = 0; i < store.data.items.length; i++) {
					if (!(store.getData().getAt(i).data.status === "Uploaded")) {
						store.getData().getAt(i).data.status = "Uploading";
						store.getData().getAt(i).commit();

						var gridRecord = Ext.getCmp('myGrid').getSelectionModel().getSelection();
						var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
						var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
						var params = 'V_TYPE=I&V_BL_NO=' + gridRecord[0].get('BL_NO') + '&V_BL_DOC_NO=' + gridRecord[0].get('BL_DOC_NO') + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;

						var xhr = new XMLHttpRequest();
						var fd = new FormData();
						fd.append("serverTimeDiff", 0);
						xhr.open("POST", 'sql/M_CC_REQ_FILE_HSPF.jsp?' + params, false);
						fd.append('index', i);
						fd.append('file', store.getData().getAt(i).data.file);
						xhr.setRequestHeader("serverTimeDiff", 0);

						xhr.send(fd);
					}
				}
				
				var fileStore = Ext.getStore('FileStore');
				fileStore.removeAll();
			   	fileStore.load({
						params : {
							V_TYPE : 'S',
							V_COMP_ID: parent.Ext.getCmp('GCOMP_ID').getValue(),
		        			V_USR_ID: parent.Ext.getCmp('GUSER_ID').getValue(),
							V_BL_NO: gridRecord[0].get('BL_NO'),
						},
						callback : function(records, operations, success) {
							Ext.toast({
								title : ' ',
								timeout : 1000,
								html : '파일첨부완료',
								style : 'text-align: center',
								align : 't',
								width : 130,
							});
							
							Ext.getCmp('fileName1').removeCls('my-text');
						}
					});
			},

			dragenter : function() {
				Ext.getCmp('fileName1').addCls('my-text');
			},

			dragleave : function() {
				Ext.getCmp('fileName1').removeCls('my-text');
			},
		} ]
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
	                    margin: '0 3 0 0',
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
            
            store: 'FileStore',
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
	                 dataIndex: 'DOC_TYPE',
	                 style: 'font-size: 12px; text-align: center; font-weight: bold;',
	                 text: '문서타입',
	                 width : 160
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
//                    format: 'Y-m-d H:m:s',
                    dataIndex: 'INSRT_DT',
                    style: 'font-size: 12px; text-align: center; font-weight: bold;',
                    text: '업로드일시',
                    width: 160,
                },
                {
                    xtype: 'gridcolumn',
                    dataIndex: 'FILE_IN_SYSTEM_NM',
                    style: 'font-size: 12px; text-align: center; font-weight: bold;',
                    text: '파일명(hidden)',
            	  hidden: true
                },
                {
                    xtype: 'gridcolumn',
                    dataIndex: 'BL_NO',
                    style: 'font-size: 12px; text-align: center; font-weight: bold;',
                    text: 'BL번호',
                    hidden: true
                },
            ],
            
            selModel: {
                selType: 'checkboxmodel',
                /*listeners: {
                	select: function(rowmodel, record, index, eOpts) {
                    	record.set('V_TYPE', 'R');
                    },
                    deselect: function(rowmodel, record, index, eOpts) {
                    	record.set('V_TYPE', '');
                    }
                },*/
                mode: 'MULTI'
            },
        }
    ],
    

});