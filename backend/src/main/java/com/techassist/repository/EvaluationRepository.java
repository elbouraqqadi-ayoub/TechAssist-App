package com.techassist.repository;

import com.techassist.model.Evaluation;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.Optional;
import java.util.UUID;

@Repository
public interface EvaluationRepository extends JpaRepository<Evaluation, UUID> {
    Optional<Evaluation> findByDemandeId(UUID demandeId);

    @Query("SELECT AVG(e.note) FROM Evaluation e JOIN e.demande d WHERE d.technicien.id = :technicienId")
    Double findAverageNoteByTechnicienId(UUID technicienId);

    @Query("SELECT COUNT(e) FROM Evaluation e JOIN e.demande d WHERE d.technicien.id = :technicienId")
    long countByTechnicienId(UUID technicienId);
}
