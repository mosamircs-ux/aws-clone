package gateway

import (
	"encoding/json"
	"net/http"

	"github.com/aws-clone/aws-clone/internal/iam"
	"github.com/aws-clone/aws-clone/internal/ec2"
	"github.com/aws-clone/aws-clone/internal/s3"
	"github.com/gorilla/mux"
)

type Gateway struct {
	Router *mux.Router
	IAM    *iam.Service
	EC2    *ec2.Service
	S3     *s3.Service
}

func NewGateway(iam *iam.Service, ec2 *ec2.Service, s3 *s3.Service) *Gateway {
	g := &Gateway{
		Router: mux.NewRouter(),
		IAM:    iam,
		EC2:    ec2,
		S3:     s3,
	}
	g.initializeRoutes()
	return g
}

func (g *Gateway) initializeRoutes() {
	// IAM routes
	g.Router.HandleFunc("/iam", g.handleIAM).Methods("POST")
	
	// EC2 routes
	g.Router.HandleFunc("/ec2", g.handleEC2).Methods("POST")
	
	// S3 routes (S3 uses paths more heavily)
	g.Router.PathPrefix("/s3/").HandlerFunc(g.handleS3)
}

func (g *Gateway) handleIAM(w http.ResponseWriter, r *http.Request) {
	action := r.URL.Query().Get("Action")
	w.Header().Set("Content-Type", "application/json")

	switch action {
	case "ListUsers":
		users, _ := g.IAM.ListUsers()
		json.NewEncoder(w).Encode(map[string]interface{}{"Users": users})
	default:
		w.WriteHeader(http.StatusNotFound)
		json.NewEncoder(w).Encode(map[string]string{"Message": "Action not found"})
	}
}

func (g *Gateway) handleEC2(w http.ResponseWriter, r *http.Request) {
	action := r.URL.Query().Get("Action")
	w.Header().Set("Content-Type", "application/json")
	w.Write([]byte(`{"Reservations": []}`))
}

func (g *Gateway) handleS3(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	w.Write([]byte(`{"Buckets": []}`))
}
