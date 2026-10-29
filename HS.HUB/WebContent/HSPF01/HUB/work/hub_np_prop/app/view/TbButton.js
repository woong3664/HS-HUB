/*
 * 신규 제품 제안 상단 툴바
 *   상태에 따라 활성/비활성이 바뀌는 버튼은 MyGridController 가 제어한다.
 */
Ext.define('HUB_NP_PROP.view.TbButton', {
    extend: 'Ext.toolbar.Toolbar',
    alias: 'widget.toolbarBtn',

    requires: [
        'Ext.container.Container',
        'Ext.toolbar.Spacer',
        'Ext.button.Button'
    ],

    cls: 'hub-toolbar',

    items: [
        {
            xtype: 'component',
            cls: 'hub-page-title',
            html: '신규 제품 제안<span class="hub-sub">공급사 신규품목 작성 및 구매팀 제출</span>'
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
            id: 'clrBtn',
            margin: '0 3 0 0',
            width: 95,
            glyph: 'xf011@FontAwesome',
            text: '초기화'
        },
        /* 조회 계열과 처리 계열 버튼 사이 간격 */
        { xtype: 'tbspacer', width: 20 },
        {
            xtype: 'button',
            id: 'newBtn',
            margin: '0 3 0 0',
            width: 80,
            cls: 'hub-btn-primary',
            glyph: 'xf055@FontAwesome',
            text: '신규'
        },
        {
            xtype: 'button',
            id: 'editBtn',
            margin: '0 3 0 0',
            width: 80,
            disabled: true,
            glyph: 'xf044@FontAwesome',
            text: '수정'
        },
        {
            xtype: 'button',
            id: 'delBtn',
            margin: '0 3 0 0',
            width: 80,
            disabled: true,
            glyph: 'xf056@FontAwesome',
            text: '삭제'
        },
        {
            xtype: 'button',
            id: 'submitBtn',
            margin: '0 3 0 0',
            width: 80,
            disabled: true,
            cls: 'hub-btn-ok',
            glyph: 'xf1d8@FontAwesome',
            text: '제출'
        },
        {
            xtype: 'button',
            id: 'cancelBtn',
            margin: '0 3 0 0',
            width: 110,
            disabled: true,
            glyph: 'xf0e2@FontAwesome',
            text: '제출취소'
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
