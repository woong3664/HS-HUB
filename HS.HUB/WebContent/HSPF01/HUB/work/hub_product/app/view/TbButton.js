/*
 * 제품소개 및 제안 상단 툴바
 *   공급사용 버튼(신규/수정/삭제/제출)과 사내용 버튼(평가/채택/반려)이 함께 있고,
 *   MyController.onLaunch 에서 롤에 따라 감춘다.
 */
Ext.define('HUB_PRODUCT.view.TbButton', {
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
            id: 'pageTitle',
            cls: 'hub-page-title',
            html: '소싱 현황'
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
        /* 상세는 행 더블클릭으로 연다. 버튼은 숨겨 둔다 */
        {
            xtype: 'button',
            id: 'detailBtn',
            hidden: true,
            margin: '0 3 0 0',
            width: 80,
            disabled: true,
            glyph: 'xf06e@FontAwesome',
            text: '상세'
        },
        /* ── 공급사 액션 ── */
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
        /* ── 사내 평가 액션 ── */
        {
            xtype: 'button',
            id: 'evalBtn',
            margin: '0 3 0 0',
            width: 110,
            disabled: true,
            glyph: 'xf0ad@FontAwesome',
            text: '평가시작'
        },
        {
            xtype: 'button',
            id: 'adoptBtn',
            margin: '0 3 0 0',
            width: 80,
            disabled: true,
            cls: 'hub-btn-ok',
            glyph: 'xf00c@FontAwesome',
            text: '채택'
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
            id: 'clsBtn',
            margin: '0 3 0 0',
            width: 80,
            glyph: 'xf00d@FontAwesome',
            text: '닫기'
        }
    ]
});
