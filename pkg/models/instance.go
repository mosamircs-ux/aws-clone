package models

import "time"

type Instance struct {
	ID               int       `json:"-"`
	InstanceID       string    `json:"InstanceId"`
	UserID           int       `json:"-"`
	ImageID          string    `json:"ImageId"`
	InstanceType     string    `json:"InstanceType"`
	State            string    `json:"State"`
	PrivateIPAddress string    `json:"PrivateIpAddress"`
	CreateDate       time.Time `json:"LaunchTime"`
}
