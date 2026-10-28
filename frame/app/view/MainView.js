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
    	'frame.store.MenuStore',
    ],

    viewModel: {
        type: 'mainview'
    },
    itemId: 'mainView',
    layout: 'border',

    items: [
        {
            xtype: 'toolbar',
            region: 'north',
            cls: 'sencha-dash-dash-headerbar shadow',
            height: 64,
            itemId: 'headerBar',
            items: [
                {
                    xtype: 'component',
                    reference: 'senchaLogo',
                    cls: 'sencha-logo',
                    html: '<div class="main-logo"><img src="resources/images/company-logo.png">Sencha</div>',
                    width: 250
                },
                {
                    margin: '0 0 0 8',
                    ui: 'header',
                    iconCls:'x-fa fa-navicon',
                    id: 'main-navigation-btn',
                    handler: 'onToggleNavigationSize'
                },
                '->',
                {
                    iconCls:'x-fa fa-search',
                    ui: 'header',
                    href: '#searchresults',
                    hrefTarget: '_self',
                    tooltip: 'See latest search'
                },
                {
                    iconCls:'x-fa fa-envelope',
                    ui: 'header',
                    href: '#email',
                    hrefTarget: '_self',
                    tooltip: 'Check your email'
                },
                {
                    iconCls:'x-fa fa-question',
                    ui: 'header',
                    href: '#faq',
                    hrefTarget: '_self',
                    tooltip: 'Help / FAQ\'s'
                },
                {
                    iconCls:'x-fa fa-th-large',
                    ui: 'header',
                    href: '#profile',
                    hrefTarget: '_self',
                    tooltip: 'See your profile'
                },
                {
                    xtype: 'tbtext',
                    text: 'Goff Smith',
                    cls: 'top-user-name'
                },
                {
                    xtype: 'image',
                    cls: 'header-right-profile-image',
                    height: 35,
                    width: 35,
                    alt:'current user image',
                    src: 'resources/images/user-profile/2.png'
                }
            ]
        },
        {
            xtype: 'treepanel',
            id: 'mentTree',
            region: 'west',
            width: 200,
            title: 'My Tree Panel',
            rootVisible: false,
            
            listeners: {
                itemclick: function(s,r) {
                        //alert(r.data.url);
                		if (r.data.url != '/')
                			{
                			
                			
		                        frame.app.gTabRow=frame.app.gTabRow+1;	
		                        var txt_tab_id='tab_txt'+frame.app.gTabRow;
		                        var id_txt=r.data.url + frame.app.gTabRow.toString();
		                        //alert(id_txt);
		                        var dynamicTab={
		                                xtype:'panel',
		                                title :''+ r.data.text,
		                                autoScroll: true,
		                                html : '<iframe name="xxx" border =0 src="'+ r.data.url +'" width="100%" height="100%"></iframe>',
		                                ///html : '<iframe name="xxx" border =0 src="/hsna/base/unit/Bunit.do" width="100%" height="100%"></iframe>',
		                                	
		                                ///  html : '   <iframe name="xxx" border =0 src="/hsn/dep/HsnDepVerMgm2.do" width="100%" height="100%"></iframe>',
		                                id :id_txt,
		                                
		                                closable : true,
		                                items: [
		                                    {
		                                        xtype: 'hiddenfield',
		                                        id: txt_tab_id , //rec.get('menuNo'),
		                                        //fieldLabel: 'Label',
		                                        value:'N'
		                                    }
		                                ],
		                                listeners:
		                                {
		                                    beforeclose:function(component, eOpts) {
		
		                                        if(component.closeMe){
		                                            component.closeMe=false;
		                                            return true;
		
		                                        }
		                                     
		                                        
		                                        //  alert(Ext.getCmp(rec.get('menuNo')).getValue());
		                                        var  sv_check=Ext.getCmp(txt_tab_id).getValue();
		                                        if (sv_check==='Y')
		                                        {
		
		                                            Ext.Msg.confirm(
		                                                "확인","자료가 변경되었습니다. 저장하지 않았습니다. 닫기를 하시겠습니까?",
		                                                function(button){
		                                                    if(button==="yes")
		                                                    {
		                                                        component.closeMe=true;
		                                                        component.close();
		                                                        //popWin230.destroy();
		                                                    }
		                                                    else
		                                                    {
		                                                        component.closeMe=false;
		
		                                                    }
		                                                }
		                                            );
		                                        }
		                                        else
		                                        {
		                                            component.closeMe=true;
		                                            component.close();
		                                        }
		                                        return false;
		
		
		
		                                    }
		                                }
		
		                            }; 
		                        
		                        var myMask = new Ext.LoadMask( Ext.getCmp('myTab'), {msg:"Please wait..."});
		                        myMask.show();
		                        setTimeout(function() {
		                            Ext.getCmp('myTab').add(dynamicTab).show();
		                            myMask.hide();
		                        }, 1000);
                			}
                        
                }
         },
            store : Ext.create('Ext.data.TreeStore',{
                root : {
                    text : '1depth',
                    expanded : true,
                    ID: 0
                },
                proxy : {
                    type : 'ajax',
                    api: {
                        read : 'sql/MenuList.jsp'
                    },
                    reader: {
                        type: 'json',
                        rootProperty: 'children'
                    }
                }
           })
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
                            title: 'Tab 1'
                        },
                        {
                            xtype: 'panel',
                            title: 'Tab 2'
                        },
                        {
                            xtype: 'panel',
                            title: 'Tab 3'
                        }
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
        }
    ]

});