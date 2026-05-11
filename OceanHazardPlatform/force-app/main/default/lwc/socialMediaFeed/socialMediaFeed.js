import { LightningElement, wire } from 'lwc';
import { getObjectInfo } from 
  'lightning/uiObjectInfoApi';
import getSocialPosts from 
  '@salesforce/apex/SocialMediaController.getPosts';

export default class SocialMediaFeed extends LightningElement {
    posts = [];

    @wire(getSocialPosts)
    wiredPosts({ data }) {
        if (data) this.posts = data;
    }
}