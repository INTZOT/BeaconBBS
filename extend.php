<?php

use Flarum\Extend;

return [
    (new Extend\Settings())
        ->serializeToForum('forumTitle', 'forum_title', null, 'BeaconBBS'),
];
