/*
 * 승인관리 상단 툴바
 */
Ext.define('HUB_APPROVAL.view.TbButton', {
    extend: 'Ext.toolbar.Toolbar',
    alias: 'widget.toolbarBtn',

    requires: [
        'Ext.container.Container',
        'Ext.button.Button'
    ],

    cls: 'hub-toolbar',

    items: [
        {
            xtype: 'component',
            cls: 'hub-page-title',
            html: '승인 관리<span class="hub-sub">소싱요청 승인 후 공급사에 소개요청</span>'
        },
        { xtype: 'container', flex: 1 },
        {
            xtype: 'button',
            id: 'selBtn',
            margin: '0 3 0 0',
            width: 80,
            glyph: 'xf002@FontAwesome',
            text: '조회'
        },
        {
            xtype: 'button',
            id: 'detailBtn',
            margin: '0 3 0 0',
            width: 80,
            disabled: true,
            glyph: 'xf06e@FontAwesome',
            text: '상세'
        },
        {
            xtype: 'button',
            id: 'apprBtn',
            margin: '0 3 0 0',
            width: 80,
            disabled: true,
            cls: 'hub-btn-ok',
            glyph: 'xf00c@FontAwesome',
            text: '승인'
        },
        {
            xtype: 'button',
            id: 'rejBtn',
            margin: '0 3 0 0',
            width: 80,
            disabled: true,
            cls: 'hub-btn-danger',
            glyph: 'xf00d@FontAwesome',
            text: '반려'
        },
        {
            xtype: 'button',
            id: 'introBtn',
            margin: '0 3 0 0',
            width: 120,
            disabled: true,
            cls: 'hub-btn-primary',
            glyph: 'xf1e0@FontAwesome',
            text: '공급사 소개요청'
        },
        {
            xtype: 'button',
            id: 'clrBtn',
            margin: '0 3 0 0',
            width: 80,
            glyph: 'xf011@FontAwesome',
            text: '초기화'
        },
        {
            xtype: 'button',
            id: 'clsBtn',
            margin: '0 3 0 0',
            width: 80,
            glyph: 'xf00d@FontAwesome',
            text: '닫기'
        }
    ]
});
