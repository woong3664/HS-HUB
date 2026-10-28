Ext.define('HUB_NP_STATUS.view.MyViewport', {
    extend: 'Ext.container.Viewport',
    alias: 'widget.myviewport',

    requires: [
        'HUB_NP_STATUS.view.TbButton',
        'HUB_NP_STATUS.view.MySearchForm',
        'HUB_NP_STATUS.view.MyGrid',
        'Ext.toolbar.Toolbar',
        'Ext.form.Panel',
        'Ext.grid.Panel'
    ],

    cls: 'hub-viewport',
    layout: { type: 'vbox', align: 'stretch' },

    items: [
        { xtype: 'toolbarBtn' },
        { xtype: 'mysearchform', bodyPadding: '8 10 0 10' },
        {
            xtype: 'container',
            flex: 1,
            padding: '0 10 10 10',
            layout: 'fit',
            items: [
                { xtype: 'myGrid', flex: 1 }
            ]
        }
    ]
});
