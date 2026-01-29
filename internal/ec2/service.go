package ec2

import (
	"database/sql"
	"fmt"
	"time"

	"github.com/aws-clone/aws-clone/pkg/models"
	"github.com/google/uuid"
)

type Service struct {
	db *sql.DB
}

func NewService(db *sql.DB) *Service {
	return &Service{db: db}
}

func (s *Service) RunInstance(userID int, imageID string, instanceType string) (*models.Instance, error) {
	instanceID := "i-" + uuid.New().String()[:17]
	now := time.Now()

	instance := &models.Instance{
		InstanceID:       instanceID,
		UserID:           userID,
		ImageID:          imageID,
		InstanceType:     instanceType,
		State:            "Running",
		PrivateIPAddress: fmt.Sprintf("10.0.0.%d", time.Now().Unix()%254),
		CreateDate:       now,
	}

	query := `INSERT INTO instances (instance_id, user_id, image_id, instance_type, state, private_ip, created_at) 
			  VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING id`
	err := s.db.QueryRow(query, instance.InstanceID, instance.UserID, instance.ImageID, instance.InstanceType, instance.State, instance.PrivateIPAddress, instance.CreateDate).Scan(&instance.ID)
	if err != nil {
		return nil, err
	}

	return instance, nil
}
