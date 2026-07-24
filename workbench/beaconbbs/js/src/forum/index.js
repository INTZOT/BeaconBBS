/**
 * BeaconBBS - Forum Frontend
 */
module.exports = {
    extend: function (app) {
        document.title = app.forum.attribute('forumTitle') || 'BeaconBBS';

        var footer = document.createElement('footer');
        footer.className = 'App-footer';
        footer.innerHTML = '<div class="container" style="text-align:center;padding:20px 0;font-size:13px;color:#94a3b8">Powered by <strong>BeaconBBS</strong></div>';
        document.getElementById('app').appendChild(footer);
    }
};
