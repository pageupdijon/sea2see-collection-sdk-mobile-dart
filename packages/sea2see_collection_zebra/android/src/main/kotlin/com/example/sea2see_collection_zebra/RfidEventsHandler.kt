package com.example.sea2see_collection_zebra

import androidx.lifecycle.MutableLiveData
import com.zebra.rfid.api3.RFIDReader
import com.zebra.rfid.api3.RfidEventsListener
import com.zebra.rfid.api3.RfidReadEvents
import com.zebra.rfid.api3.RfidStatusEvents
import com.zebra.rfid.api3.TagData
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.EventChannel.StreamHandler

class RfidEventsHandler(
    private val reader: RFIDReader,
    private val onTagRead: (String) -> Unit
) :
    RfidEventsListener {

    override fun eventReadNotify(p0: RfidReadEvents?) {
        val tags: Array<TagData> = reader.Actions.getReadTags(100)
        for (tag in tags) {
            onTagRead(tag.tagID)
        }
    }

    override fun eventStatusNotify(p0: RfidStatusEvents?) {
        println(
            "Status Notification: " +
                    p0?.StatusEventData?.statusEventType
        );
    }
}