Ext.define('frame.view.MainView', {
    extend: 'Ext.container.Viewport',
    alias: 'widget.mainview',

    requires: [
        'frame.view.MainViewViewModel',
        'Ext.toolbar.Toolbar',
        'Ext.tree.Panel',
        'Ext.tree.View',
        'Ext.tab.Panel',
        'Ext.tab.Tab',
        'Ext.ux.TabCloseMenu',
        'Ext.ux.TabReorderer',
        'Ext.button.Segmented',
    ],

    viewModel: {
        type: 'mainview'
    },
    itemId: 'mainView',
    layout: {
        type: 'hbox',
        align: 'stretch'
    },
    id: 'mainView',
    items: [
        {
            xtype: 'container',
            layout: {
                type: 'hbox',
                align: 'stretch'
            },
            items: [
                {
                    xtype: 'container',
                    layout: {
                        type: 'vbox',
                        align: 'stretch'
                    },
                    items: [
                        {
                            xtype: 'treepanel',
                            id: 'mentTree',
                            cls: 'mentTree',
                            width: 250,
                            layout: 'fit',
                            flex: 1,
                            scrollable: true,
                            autoScroll: true,
                            reserveScrollbar: true,
                            header: false,
                            rootVisible: false,
                            rowLines: true,
                            store: Ext.create('Ext.data.TreeStore', {
                                storeId: 'MenuStore',
                                root: {
                                    text: '1depth',
                                    expanded: false,
                                    id: 0
                                },
                                proxy: {
                                    type: 'ajax',
                                    url: 'sql/HubMenuList.jsp',
                                    reader: {
                                        type: 'json',
                                        rootProperty: 'children'
                                    }
                                }
                            }),
                            renderTo: Ext.getBody(),
                            listeners: {
                                afteritemexpand: function(node, index, item, eOpts) {
                                    if (node.lastChild == null) {
                                        var redirect = '/HSPF01/common/login/login.jsp';
                                        window.location = redirect;
                                    }
                                },
                                afteritemcollapse: function(node, index, item, eOpts) {
                                    if (node.lastChild == null) {
                                        var redirect = '/HSPF01/common/login/login.jsp';
                                        window.location = redirect;
                                    }
                                },
                                itemclick: function(s, r) {
                                    // SECTION/MENU 노드는 탭을 열지 않는다
                                    if (r.data.url == '/') { return; }

                                    // Z_HUB_MENU_HSPF.READY_YN = 'N' : 화면 미구축 메뉴
                                    if (r.data.ready_yn === 'N') {
                                        Ext.toast({
                                            title: ' ',
                                            timeout: 1500,
                                            html: r.data.text + ' 화면은 준비중입니다.',
                                            style: 'text-align: center',
                                            align: 't',
                                            width: 220,
                                        });
                                        return;
                                    }

                                    frame.app.gTabRow = frame.app.gTabRow + 1;
                                    var txt_tab_id = 'tab_txt' + frame.app.gTabRow;
                                    var id_txt = r.data.url + frame.app.gTabRow.toString();
                                    var prefix = '';

                                    if (r.data.url.indexOf('HSPF03') >= 1) {
                                        prefix = '철강-';
                                    }
                                    else if (r.data.url.indexOf('HSPF02') >= 1) {
                                        prefix = '일반무역-';
                                    }
                                    else {
                                        prefix = '';
                                    }

                                    var dynamicTab = {
                                        xtype: 'panel',
                                        title: prefix + r.data.text,
                                        autoScroll: true,
                                        html: '<iframe name="xxx" border =0 src="' + r.data.url + '" width="100%" height="100%"></iframe>',
                                        id: id_txt,
                                        reorderable: true,
                                        closable: true,
                                        items: [
                                            {
                                                xtype: 'hiddenfield',
                                                id: txt_tab_id, // rec.get('menuNo'),
                                                value: 'N'
                                            }
                                        ],
                                        listeners: {
                                            beforeclose: function(component, eOpts) {

                                                if (component.closeMe) {
                                                    component.closeMe = false;
                                                    return true;
                                                }
                                                var sv_check = Ext.getCmp(txt_tab_id).getValue();
                                                if (sv_check === 'Y') {
                                                    Ext.Msg.confirm(
                                                        "확인", "자료가 변경되었습니다. 저장하지 않았습니다. 닫기를 하시겠습니까?",
                                                        function(button) {
                                                            if (button === "yes") {
                                                                component.closeMe = true;
                                                                component.close();
                                                            }
                                                            else {
                                                                component.closeMe = false;
                                                            }
                                                        }
                                                    );
                                                }
                                                else {
                                                    component.closeMe = true;
                                                    component.close();
                                                }
                                                return false;
                                            }
                                        }
                                    };
                                    var myMask = new Ext.LoadMask(Ext.getCmp('myTab'), { msg: "Please wait..." });
                                    myMask.show();
                                    setTimeout(function() {
                                        Ext.getCmp('myTab').add(dynamicTab).show();
                                        myMask.hide();
                                    }, 1000);
                                }
                            },
                        }
                    ]
                }
            ],
        },
        {
            xtype: 'container',
            flex: 1,
            height: 150,
            layout: {
                type: 'vbox',
                align: 'stretch'
            },
            items: [
                {

                    xtype: 'toolbar',
                    region: 'north',
                    cls: 'sencha-dash-dash-headerbar shadow',
                    height: 45,
                    itemId: 'headerBar',
                    items: [
                        {
                        	xtype: 'image',
                        	src: '/HSPF01/common/img/main_top.png',
                        	height: 30,
                        	style: 'opacity: 0.7'
//		                        	flex:1,
                        },
                        {
                        	xtype: 'image',
                        	src: '/HSPF01/common/img/main_top2.png',
                        	height: 30,
                        	flex:1,
                        	margin: '0 7 0 -20',
                        	style: 'opacity: 0.7'
                        },
                        {
                            xtype: 'image',
                            height: 30,
                            width: 30,
                            glyph: 'f2bd@FontAwesome',
                            cls: 'fa-info-hspf',
                            listeners: {
                            	el: {
                            		click: function() {
                            			 var popup = Ext.create("frame.view.MyWindow1");
                            			 popup.show();

                            			 Ext.getCmp('w_usr_id').setValue(Ext.getCmp('GUSER_ID').getValue());
                            			 Ext.getCmp('w_usr_nm').setValue(Ext.getCmp('GUSER_NM').getValue());
                            			 Ext.getCmp('w_usr_bp_nm').setValue(Ext.getCmp('GBP_NM').getValue());
                            			 Ext.getCmp('w_usr_bp_cd').setValue(Ext.getCmp('GBP_CD').getValue());
                            			 Ext.getCmp('w_usr_dept').setValue(Ext.getCmp('GDEPT_NM').getValue());
                            			 Ext.getCmp('w_usr_posit').setValue(Ext.getCmp('GPOSIT_NM').getValue());
                            			 Ext.getCmp('w_usr_tel_no').setValue(Ext.getCmp('GTEL_NO').getValue());
                            			 Ext.getCmp('w_usr_handtel').setValue(Ext.getCmp('GHAND_TEL').getValue());
                            			 Ext.getCmp('w_usr_fax').setValue(Ext.getCmp('GFAX_NO').getValue());
                            			 Ext.getCmp('w_usr_address').setValue(Ext.getCmp('GADDRESS').getValue());
                            			 Ext.getCmp('w_usr_email').setValue(Ext.getCmp('GEMAIL').getValue());

                            			 if(Ext.getCmp('GEMAIL_YN').getValue() == 'Y') {
                            				 Ext.getCmp('w_usr_email_yn').setValue(true);
                            			 } else {
                            				 Ext.getCmp('w_usr_email_yn').setValue(false);
                            			 }

                            		}
                            	}
                            }
                        },
                        {
							xtype: 'label',
							id: 'lblUsr',
						},
						{
							xtype: 'label',
							id: 'lblComp',
						},
						{
                            xtype: 'container',
                        },
                        {
                            xtype: 'button',
                            glyph: 'f08b@FontAwesome',
                            id: 'logoutBtn',
                            cls: 'fa-logout',
                            style: 'background-color: #ffffff; border-radius: 5px;',
                            tooltip: '로그아웃'
                        }
                    ]
                },
                {

                    xtype: 'panel',
                    region: 'center',
                    flex: 1,
                    itemId: 'contentPanel',
                    layout: 'card',
                    items: [
                        {
                            xtype: 'tabpanel',
                            id: 'myTab',
                            activeTab: 0,
                            items: [
										 {
										 xtype: 'panel',
										 html: '<img src="/HSPF01/common/img/main.png" alt="panoramic image" width="80%" border="0">',
										 bodyStyle: 'text-align: center',
										 glyph: 'f015@FontAwesome',
										 cls: 'fa-my-home'
										 },
                            ],
                            plugins: [
                                {
                                    ptype: 'tabclosemenu'
                                },
                                {
                                    ptype: 'tabreorderer'
                                }
                            ]
                        }
                    ]

                },
                {
                    xtype: 'hiddenfield',
                    flex: 1,
                    id: 'GCOMP_ID',
                    fieldLabel: 'Label'
                },
                {
                    xtype: 'hiddenfield',
                    flex: 1,
                    id: 'GCOMP_NM',
                    fieldLabel: 'Label'
                },
                {
                    xtype: 'hiddenfield',
                    flex: 1,
                    id: 'GUSER_ID',
                    fieldLabel: 'Label'
                }, {
                    xtype: 'hiddenfield',
                    flex: 1,
                    id: 'GUSER_NM',
                    fieldLabel: 'Label'
                }, {
                    xtype: 'hiddenfield',
                    flex: 1,
                    id: 'GDEPT_CD',
                    fieldLabel: 'Label'
                },{
                    xtype: 'hiddenfield',
                    flex: 1,
                    id: 'GDEPT_NM',
                    fieldLabel: 'Label'
                }, {
                    xtype: 'hiddenfield',
                    flex: 1,
                    id: 'GPOSIT_NM',
                    fieldLabel: 'Label'
                }, {
                    xtype: 'hiddenfield',
                    flex: 1,
                    id: 'GBP_CD',
                    fieldLabel: 'Label'
                }, {
                    xtype: 'hiddenfield',
                    flex: 1,
                    id: 'GTEL_NO',
                    fieldLabel: 'Label'
                }, {
                    xtype: 'hiddenfield',
                    flex: 1,
                    id: 'GHAND_TEL',
                    fieldLabel: 'Label'
                }, {
                    xtype: 'hiddenfield',
                    flex: 1,
                    id: 'GFAX_NO',
                    fieldLabel: 'Label'
                }, {
                    xtype: 'hiddenfield',
                    flex: 1,
                    id: 'GADDRESS',
                    fieldLabel: 'Label'
                },
                {
                    xtype: 'hiddenfield',
                    flex: 1,
                    id: 'GEMAIL',
                    fieldLabel: 'Label'
                },
                {
                	xtype: 'hiddenfield',
                	flex: 1,
                	id: 'GEMAIL_YN',
                	fieldLabel: 'Label'
                },
                {
                	xtype: 'hiddenfield',
                	flex: 1,
                	id: 'GROLE_CD',
                	fieldLabel: 'Label'
                },
                {
                	xtype: 'hiddenfield',
                	flex: 1,
                	id: 'GEMP_NO',
                	fieldLabel: 'Label'
                },
                {
                	xtype: 'hiddenfield',
                	flex: 1,
                	id: 'GBP_NM',
                	fieldLabel: 'Label'
                },
                {
                	xtype: 'hiddenfield',
                	flex: 1,
                	id: 'MAIN_SERVER_YN',
                	//테스트서버인지 메인서버인지 구분하기위해 사용.
                	fieldLabel: 'Label'
                },
            ]

        }
    ]
});
