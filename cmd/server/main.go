package main

import (
	"database/sql"
	"fmt"
	"log"
	"net/http"
	"os"

	"github.com/aws-clone/aws-clone/internal/ec2"
	"github.com/aws-clone/aws-clone/internal/gateway"
	"github.com/aws-clone/aws-clone/internal/iam"
	"github.com/aws-clone/aws-clone/internal/s3"
	_ "github.com/lib/pq"
)

func main() {
	dbURL := os.Getenv("DATABASE_URL")
	if dbURL == "" {
		dbURL = "postgres://awsclone:password@localhost:5432/awsclone?sslmode=disable"
	}

	db, err := sql.Open("postgres", dbURL)
	if err != nil {
		log.Fatal(err)
	}
	defer db.Close()

	// Verify connection
	err = db.Ping()
	if err != nil {
		log.Printf("Warning: Could not connect to database: %v", err)
	}

	iamSvc := iam.NewService(db)
	ec2Svc := ec2.NewService(db)
	s3Svc := s3.NewService(db)

	gw := gateway.NewGateway(iamSvc, ec2Svc, s3Svc)

	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	fmt.Printf("AWS Clone API Gateway running on port %s...\n", port)
	log.Fatal(http.ListenAndServe(":"+port, gw.Router))
}
